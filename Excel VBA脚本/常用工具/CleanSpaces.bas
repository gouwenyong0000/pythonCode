Attribute VB_Name = "ToolCleanSpaces"
Option Explicit

' 清理多余空格
' 选中含标题的数据区域，例如 A1:H500。
' 独立标准模块。用 Ctrl+M 导入，按 Alt+F8 运行 CleanSpaces。
' 只在当前工作簿末尾添加结果表，原表数据保持不变。
Public Sub CleanSpaces()
    Dim wb As Workbook, src As Worksheet, dest As Worksheet
    Dim output() As Variant, nr As Long, nc As Long, r As Long, c As Long
    Dim block As Range, data As Variant
    Dim oldScreen As Boolean, problem As String
    Dim txt As String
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

    If block.CountLarge > 1000000 Then
        MsgBox "请缩小到实际数据区域，每次最多处理 100 万个单元格。", vbInformation
        Exit Sub
    End If
    If IsNull(block.MergeCells) Then GoTo BadRange
    If block.MergeCells Then GoTo BadRange
    ' 一次性读取公式结果和常量，减少逐个访问单元格的开销。
    data = block.Value2
    Application.ScreenUpdating = False

    ' 保留换行和正常的内部空格。只处理文本，不转换数字或错误值。
    ReDim output(1 To nr, 1 To nc)
    For r = 1 To nr
        For c = 1 To nc
            output(r, c) = data(r, c)
            If r > 1 And VarType(data(r, c)) = vbString Then
                txt = Replace(data(r, c), ChrW(12288), " ")
                txt = Replace(txt, ChrW(160), " ")
                txt = Replace(txt, vbTab, " ")
                txt = Trim$(txt)
                Do While InStr(txt, "  ") > 0
                    txt = Replace(txt, "  ", " ")
                Loop
                output(r, c) = txt
            End If
        Next c
    Next r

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
    MsgBox "选中含标题的数据区域，例如 A1:H500。 请选择连续区域，至少两行，不包含合并单元格。", vbInformation
    Exit Sub
Failed:
    problem = Err.Description
    Application.ScreenUpdating = oldScreen
    MsgBox "操作未完成：" & problem, vbExclamation
End Sub
