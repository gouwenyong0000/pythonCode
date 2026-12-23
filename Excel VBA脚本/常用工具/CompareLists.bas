Attribute VB_Name = "ToolCompareLists"
Option Explicit

' 核对两列名单
' 选中含标题的相邻两列，例如 A1:B500。
' 独立标准模块。用 Ctrl+M 导入，按 Alt+F8 运行 CompareLists。
' 只在当前工作簿末尾添加结果表，原表数据保持不变。
Public Sub CompareLists()
    Dim wb As Workbook, src As Worksheet, dest As Worksheet
    Dim output() As Variant, nr As Long, nc As Long, r As Long, c As Long
    Dim block As Range, data As Variant
    Dim oldScreen As Boolean, problem As String
    Dim lists(1 To 2) As Object, k As String
    oldScreen = Application.ScreenUpdating
    On Error GoTo Failed
    If Not TypeOf ActiveSheet Is Worksheet Then
        MsgBox "请先打开数据工作表。", vbInformation
        Exit Sub
    End If
    Set src = ActiveSheet
    Set wb = src.Parent
    If wb.ProtectStructure Then
        MsgBox "工作簿结构受保护，无法新增结果表。", vbExclamation
        Exit Sub
    End If

    ' 选区第一行是标题。限制大小，避免误选整列时分配过多内存。
    If TypeName(Selection) <> "Range" Then GoTo BadRange
    Set block = Selection
    If block.Areas.Count <> 1 Then GoTo BadRange
    nr = block.Rows.Count
    nc = block.Columns.Count
    If nr < 2 Then GoTo BadRange
    If nc <> 2 Then GoTo BadRange

    If block.CountLarge > 1000000 Then
        MsgBox "请缩小到实际数据区域，每次最多处理 100 万个单元格。", vbInformation
        Exit Sub
    End If
    If IsNull(block.MergeCells) Then GoTo BadRange
    If block.MergeCells Then GoTo BadRange
    ' 一次性读取公式结果和常量，减少逐个访问单元格的开销。
    data = block.Value2
    Application.ScreenUpdating = False

    ' 两列分别建立索引。比较是否出现在对方整列，不要求在同一行。
    For c = 1 To 2
        Set lists(c) = CreateObject("Scripting.Dictionary")
        lists(c).CompareMode = vbTextCompare
        For r = 2 To nr
            k = MatchText(data(r, c))
            If Len(k) > 0 Then lists(c).Item(k) = True
        Next r
    Next c
    nc = 4
    ReDim output(1 To nr, 1 To nc)
    For c = 1 To 2
        output(1, 2 * c - 1) = data(1, c)
        output(1, 2 * c) = IIf(c = 1, "右列中是否存在", "左列中是否存在")
        For r = 2 To nr
            output(r, 2 * c - 1) = data(r, c)
            k = MatchText(data(r, c))
            If Len(k) > 0 Then
                output(r, 2 * c) = IIf(lists(3 - c).Exists(k), "有", "缺失")
            End If
        Next r
    Next c

    ' 放在最后一个标签之后，让 Excel 自动分配不重复的表名。
    Set dest = wb.Worksheets.Add(After:=wb.Sheets(wb.Sheets.Count))
    ' 文本按原样写出，避免前导零消失或等号开头的内容变成公式。
    For r = 1 To nr
        For c = 1 To nc
            If VarType(output(r, c)) = vbString Then
                If Len(output(r, c)) > 0 Then output(r, c) = "'" & output(r, c)
            End If
        Next c
    Next r
    With dest.Cells(1, 1).Resize(nr, nc)
        .Value = output
        With .Rows(1)
            .Interior.Color = RGB(36, 80, 110)
            .Font.Color = vbWhite
            .Font.Bold = True
            .RowHeight = 22
        End With
        .Columns.AutoFit
        For c = 1 To nc
            If .Columns(c).ColumnWidth > 55 Then .Columns(c).ColumnWidth = 55
        Next c
        If nr > 1 Then .AutoFilter
    End With

    Application.ScreenUpdating = oldScreen
    Exit Sub
BadRange:
    MsgBox "选中含标题的相邻两列，例如 A1:B500。 请选择连续区域，至少两行，不包含合并单元格。", vbInformation
    Exit Sub
Failed:
    problem = Err.Description
    Application.ScreenUpdating = oldScreen
    MsgBox "操作未完成：" & problem, vbExclamation
End Sub

' 去除两端普通空格。错误值和空白不参与统计，数字 1 与文本 1 视为相同。
Private Function MatchText(ByVal v As Variant) As String
    If IsError(v) Then Exit Function
    MatchText = Trim$(CStr(v))
End Function
