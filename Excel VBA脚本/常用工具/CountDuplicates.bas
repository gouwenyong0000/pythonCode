Attribute VB_Name = "ToolCountDuplicates"
Option Explicit

' 统计重复项
' 选中含标题的一列，例如 B1:B500。
' 独立标准模块。用 Ctrl+M 导入，按 Alt+F8 运行 CountDuplicates。
' 只在当前工作簿末尾添加结果表，原表数据保持不变。
Public Sub CountDuplicates()
    Dim wb As Workbook, src As Worksheet, dest As Worksheet
    Dim output() As Variant, nr As Long, nc As Long, r As Long, c As Long
    Dim block As Range, data As Variant
    Dim oldScreen As Boolean, problem As String
    Dim counts As Object, k As String, n As Long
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
    If nc <> 1 Then GoTo BadRange

    If block.CountLarge > 1000000 Then
        MsgBox "请缩小到实际数据区域，每次最多处理 100 万个单元格。", vbInformation
        Exit Sub
    End If
    If IsNull(block.MergeCells) Then GoTo BadRange
    If block.MergeCells Then GoTo BadRange
    ' 一次性读取公式结果和常量，减少逐个访问单元格的开销。
    data = block.Value2
    Application.ScreenUpdating = False

    ' 字典按首次出现的顺序汇总。使用晚绑定，无需勾选额外引用。
    Set counts = CreateObject("Scripting.Dictionary")
    counts.CompareMode = vbTextCompare
    For r = 2 To nr
        k = MatchText(data(r, 1))
        If Len(k) > 0 Then counts(k) = counts(k) + 1
    Next r
    ' 按原顺序再次扫描，删除已输出的键，保证同一重复项只列一次。
    n = 1
    Dim entry As Variant
    For Each entry In counts.Keys
        If counts(entry) > 1 Then n = n + 1
    Next entry
    If n = 1 Then
        Application.ScreenUpdating = oldScreen
        MsgBox "没有重复项。", vbInformation
        Exit Sub
    End If
    ReDim output(1 To n, 1 To 3)
    output(1, 1) = "重复值"
    output(1, 2) = "出现次数"
    output(1, 3) = "首次出现的原表行号"
    n = 1
    For r = 2 To nr
        k = MatchText(data(r, 1))
        If counts.Exists(k) Then
            If counts(k) > 1 Then
                n = n + 1
                output(n, 1) = k
                output(n, 2) = counts(k)
                output(n, 3) = block.Row + r - 1
            End If
            counts.Remove k
        End If
    Next r
    nr = n
    nc = 3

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
    MsgBox "选中含标题的一列，例如 B1:B500。 请选择连续区域，至少两行，不包含合并单元格。", vbInformation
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
