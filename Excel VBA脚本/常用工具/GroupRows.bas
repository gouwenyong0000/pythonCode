Attribute VB_Name = "GroupRows"
Option Explicit
Option Compare Binary

' 单文件版。只导入这个标准模块，工作表代码窗口中无需粘贴内容。
' 选中数据表后运行 EnableGroupColors，保存为 xlsm。
' 已启用的表每隔两秒检查一次，包含公式计算结果。Excel 忙碌时会推迟执行。
' 请确认左右边界。宏覆盖范围内的底色，不改变数值、字体和边框。
' 1. 按 Alt + F11 打开 VBA 编辑器。
' 2. 移除旧的 GroupRows 和 GroupRowWatcher 模块（如果存在）。
' 3. 清除 Sheet1 中之前的着色脚本。
' 4. 按 Ctrl + M，导入新下载的 GroupRows.bas。
' 5. 返回 Excel，按 Alt + F8，运行 EnableGroupColors。
' 6. 保存为 .xlsm 格式。

' ===== 一、常用配置。列名用英文字母，行号用整数 =====
Private Const WATCH_COL As String = "B"     ' 分组依据。A 列的流水号不参与比较。
Private Const FIRST_ROW As Long = 2          ' 跳过第 1 行表头，从第 2 行开始。
Private Const LEFT_COL As String = "A"      ' 着色范围左边界，包含该列。
Private Const RIGHT_COL As String = "H"     ' 只想给截图中的两列上色时改为 "B"。
Private Const INTERVAL_SECONDS As Long = 2   ' 检查间隔，建议大表适当调大。
Private Const FLAG_NAME As String = "_GroupRowsEnabledV1"
Private snapshots As Collection
Private nextRun As Date
Private callbackName As String
Private scheduled As Boolean

' ===== 二、通过 Alt+F8 运行的入口 =====
Public Sub EnableGroupColors()
    Dim ws As Excel.Worksheet
    Set ws = SelectedDataSheet()
    If ws Is Nothing Then Exit Sub
    On Error GoTo Failed
    UpdateSheet ws, True
    If Not IsEnabled(ws) Then
        ws.Names.Add Name:=FLAG_NAME, RefersTo:="=1", Visible:=False
    End If
    ScheduleCheck
    MsgBox ws.Name & " 已启动自动着色，请保存工作簿。", vbInformation
    Exit Sub
Failed:
    MsgBox "启动失败：" & Err.Description, vbExclamation
End Sub

Public Sub RefreshGroupColors()
    ' 只刷新一次，不改变当前表的自动监控状态。
    Dim ws As Excel.Worksheet
    Set ws = SelectedDataSheet()
    If ws Is Nothing Then Exit Sub
    On Error GoTo Failed
    UpdateSheet ws, True
    Exit Sub
Failed:
    MsgBox Err.Description, vbExclamation
End Sub

Public Sub DisableGroupColors()
    ' 仅停用当前工作表，保留现有颜色。
    Dim ws As Excel.Worksheet
    Dim marker As Excel.Name
    Set ws = SelectedDataSheet()
    If ws Is Nothing Then Exit Sub
    Set marker = FindFlag(ws)
    If Not marker Is Nothing Then marker.Delete
    For Each ws In ThisWorkbook.Worksheets
        If IsEnabled(ws) Then Exit Sub
    Next ws
    Auto_Close
End Sub

Public Sub Auto_Open()
    ' 用隐藏的工作表级名称保存开关，不占用单元格。
    CheckGroupColors
End Sub

Public Sub Auto_Close()
    ' 关闭工作簿时，使用预约时保存的准确时间和宏名取消任务。
    If scheduled Then
        On Error Resume Next
        Application.OnTime EarliestTime:=nextRun, Procedure:=callbackName, Schedule:=False
        On Error GoTo 0
        scheduled = False
    End If
End Sub

' ===== 三、每个工作簿只预约一个任务，多个已启用工作表共用 =====
Private Sub ScheduleCheck()
    If scheduled Then Exit Sub
    nextRun = DateAdd("s", INTERVAL_SECONDS, Now)
    callbackName = "'" & Replace(ThisWorkbook.Name, "'", "''") & "'!GroupRows.CheckGroupColors"
    Application.OnTime EarliestTime:=nextRun, Procedure:=callbackName
    scheduled = True
End Sub

Public Sub CheckGroupColors()
    Dim ws As Excel.Worksheet
    Dim anyEnabled As Boolean
    If scheduled Then
        If Now < nextRun Then Exit Sub
    End If
    scheduled = False
    On Error GoTo Failed
    For Each ws In ThisWorkbook.Worksheets
        If IsEnabled(ws) Then
            anyEnabled = True
            UpdateSheet ws, False
        End If
    Next ws
    If anyEnabled Then ScheduleCheck
    Exit Sub
Failed:
    ' 出错后暂停，避免每两秒重复弹窗。
    MsgBox "自动着色已暂停，请解决问题后重新启用。" & vbCrLf & Err.Description, vbExclamation
End Sub

Private Function SelectedDataSheet() As Excel.Worksheet
    If Application.ActiveWorkbook Is ThisWorkbook Then
        If TypeOf Application.ActiveSheet Is Excel.Worksheet Then
            Set SelectedDataSheet = Application.ActiveSheet
            Exit Function
        End If
    End If
    MsgBox "请先选中导入本模块的工作簿中的数据表。", vbExclamation
End Function

Private Function FindFlag(ByVal ws As Excel.Worksheet) As Excel.Name
    ' 忽略工作表名前的引号和工作簿限定符，只比较感叹号后的本地名称。
    Dim item As Excel.Name
    For Each item In ws.Names
        If Mid$(item.Name, InStrRev(item.Name, "!") + 1) = FLAG_NAME Then
            Set FindFlag = item
            Exit Function
        End If
    Next item
End Function

Private Function IsEnabled(ByVal ws As Excel.Worksheet) As Boolean
    Dim marker As Excel.Name
    Set marker = FindFlag(ws)
    IsEnabled = Not (marker Is Nothing)
End Function

Private Sub UpdateSheet(ByVal ws As Excel.Worksheet, ByVal forcePaint As Boolean)
    Dim watchColumn As Long, lastRow As Long, previousEnd As Long
    Dim rawValues As Variant, oldValues As Variant, groupValues As Variant
    Dim i As Long, rowCount As Long, needsPaint As Boolean
    watchColumn = ws.Columns(WATCH_COL).Column
    lastRow = ws.Cells(ws.Rows.Count, watchColumn).End(xlUp).Row
    If Not IsEmpty(ws.Cells(ws.Rows.Count, watchColumn).Value2) Then lastRow = ws.Rows.Count
    If lastRow < FIRST_ROW Then lastRow = FIRST_ROW - 1
    rowCount = lastRow - FIRST_ROW + 1

    ' 第 0 项记录行数，第 1 项开始依次存储 B2、B3 等的值。
    ReDim groupValues(0 To rowCount)
    groupValues(0) = rowCount
    If rowCount > 0 Then
        ' 至少读两个单元格，避免单个单元格的 Value2 返回标量。
        rawValues = ws.Range(ws.Cells(FIRST_ROW, watchColumn), ws.Cells(Application.Max(lastRow, FIRST_ROW + 1), watchColumn)).Value2
        For i = 1 To rowCount
            groupValues(i) = CStr(rawValues(i, 1))
        Next i
    End If

    ' 根据工作表代码名取回上一次数据，工作表标签改名不会影响缓存。
    If snapshots Is Nothing Then Set snapshots = New Collection
    On Error Resume Next
    oldValues = snapshots.Item(ws.CodeName)
    On Error GoTo 0
    needsPaint = True
    previousEnd = FIRST_ROW - 1
    If IsArray(oldValues) Then
        previousEnd = previousEnd + oldValues(0)
        If Not forcePaint And previousEnd = lastRow Then
            needsPaint = False
            For i = 1 To rowCount
                If groupValues(i) <> oldValues(i) Then
                    needsPaint = True
                    Exit For
                End If
            Next i
        End If
    End If
    If Not needsPaint Then Exit Sub
    If Not PaintGroups(ws, groupValues, lastRow, previousEnd) Then
        Err.Raise vbObjectError + 513, "GroupRows", "请检查工作表保护和列配置。"
    End If
    If IsArray(oldValues) Then snapshots.Remove ws.CodeName
    snapshots.Add groupValues, ws.CodeName
End Sub

' ===== 四、按连续值整块着色，空白行分隔，20 色循环 =====
Private Function PaintGroups(ByVal ws As Excel.Worksheet, ByRef groupValues As Variant, ByVal lastRow As Long, ByVal previousEnd As Long) As Boolean
    Dim fillColors(0 To 19) As Long
    Dim currentValue As String, previousValue As String
    Dim firstCol As Long, lastCol As Long
    Dim r As Long, startRow As Long, colorIndex As Long
    Dim oldScreen As Boolean
    oldScreen = Application.ScreenUpdating
    On Error GoTo PaintError
    firstCol = ws.Columns(LEFT_COL).Column
    lastCol = ws.Columns(RIGHT_COL).Column
    Application.ScreenUpdating = False

    ' 清空尾部数据时，只移除上次着色范围内多出的底色。
    If previousEnd > lastRow Then
        ws.Range(ws.Cells(lastRow + 1, firstCol), ws.Cells(previousEnd, lastCol)).Interior.Pattern = xlNone
    End If
    If lastRow < FIRST_ROW Then GoTo Success

    ' 20 种浅色。RGB 三个参数依次是红、绿、蓝，取值范围均为 0 到 255。
    ' 如需更换颜色，只改对应行的三个数值，保留数组编号。
    fillColors(0) = RGB(218, 234, 246)  ' 浅蓝
    fillColors(1) = RGB(250, 228, 211)  ' 浅杏
    fillColors(2) = RGB(220, 240, 225)  ' 薄荷绿
    fillColors(3) = RGB(236, 224, 246)  ' 淡紫
    fillColors(4) = RGB(249, 240, 204)  ' 奶黄
    fillColors(5) = RGB(213, 238, 237)  ' 浅青
    fillColors(6) = RGB(248, 221, 228)  ' 樱粉
    fillColors(7) = RGB(226, 234, 208)  ' 浅橄榄绿
    fillColors(8) = RGB(224, 228, 247)  ' 雾蓝
    fillColors(9) = RGB(245, 231, 216)  ' 浅米棕
    fillColors(10) = RGB(211, 237, 227)  ' 水绿
    fillColors(11) = RGB(243, 222, 239)  ' 浅藕紫
    fillColors(12) = RGB(232, 240, 212)  ' 嫩绿
    fillColors(13) = RGB(215, 232, 239)  ' 灰蓝
    fillColors(14) = RGB(248, 225, 219)  ' 浅珊瑚粉
    fillColors(15) = RGB(221, 235, 215)  ' 鼠尾草绿
    fillColors(16) = RGB(231, 226, 242)  ' 薰衣草紫
    fillColors(17) = RGB(248, 236, 213)  ' 米黄
    fillColors(18) = RGB(214, 239, 243)  ' 冰蓝
    fillColors(19) = RGB(241, 223, 229)  ' 淡玫瑰粉

    startRow = FIRST_ROW
    colorIndex = -1
    ' 比实际数据多走一步，用空值收尾，确保最后一组也会被写入。
    ' 例如 A、A、B、A 为三组。比较时区分大小写，保留前后空格。
    For r = FIRST_ROW To lastRow + 1
        currentValue = vbNullString
        If r <= lastRow Then currentValue = groupValues(r - FIRST_ROW + 1)
        If r = FIRST_ROW Or currentValue <> previousValue Or r > lastRow Then
            ' 值变化时，上一组止于当前行的前一行。按整块设置底色。
            If r > startRow Then
                With ws.Range(ws.Cells(startRow, firstCol), ws.Cells(r - 1, lastCol)).Interior
                    If Len(previousValue) = 0 Then
                        ' 空白行断开分组，清除底色且不占用颜色编号。
                        .Pattern = xlNone
                    Else
                        .Pattern = xlSolid
                        .Color = fillColors(colorIndex)
                    End If
                End With
            End If
            ' 下标从 0 到 19，取余后第 21 组再次使用第 1 种颜色。
            If Len(currentValue) > 0 Then colorIndex = (colorIndex + 1) Mod (UBound(fillColors) + 1)
            previousValue = currentValue
            startRow = r
        End If
    Next r
Success:
    PaintGroups = True
RestoreScreen:
    ' 无论成功还是出错，都恢复 Excel 原先的屏幕刷新状态。
    Application.ScreenUpdating = oldScreen
    Exit Function
PaintError:
    MsgBox ws.Name & " 着色失败：" & Err.Description, vbExclamation
    Resume RestoreScreen
End Function
