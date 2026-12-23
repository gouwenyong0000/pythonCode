Attribute VB_Name = "ToolBuildSheetIndex"
Option Explicit

' 生成可点击的工作表目录
' 打开目标工作簿中的任意工作表，无需选择数据。
' 独立标准模块。用 Ctrl+M 导入，按 Alt+F8 运行 BuildSheetIndex。
' 只在当前工作簿末尾添加结果表，原表数据保持不变。
Public Sub BuildSheetIndex()
    Dim wb As Workbook, src As Worksheet, dest As Worksheet
    Dim output() As Variant, nr As Long, nc As Long, r As Long, c As Long
    Dim oldScreen As Boolean, problem As String
    Dim sh As Worksheet, sheetNames() As String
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
    Application.ScreenUpdating = False

    ' 在新增目录之前收集可见工作表，跳过隐藏表和图表页。
    nr = 1
    For Each sh In wb.Worksheets
        If sh.Visible = xlSheetVisible Then nr = nr + 1
    Next sh
    nc = 2
    ReDim sheetNames(1 To nr)
    ReDim output(1 To nr, 1 To nc)
    output(1, 1) = "序号"
    output(1, 2) = "点击跳转到工作表"
    r = 1
    For Each sh In wb.Worksheets
        If sh.Visible = xlSheetVisible Then
            r = r + 1
            sheetNames(r) = sh.Name
            output(r, 1) = r - 1
            output(r, 2) = sh.Name
        End If
    Next sh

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

    ' 表名中的单引号必须写成两个单引号，才能生成有效的内部地址。
    For r = 2 To nr
        dest.Hyperlinks.Add Anchor:=dest.Cells(r, 2), Address:="", _
            SubAddress:="'" & Replace(sheetNames(r), "'", "''") & "'!A1", _
            TextToDisplay:=sheetNames(r)
    Next r

    Application.ScreenUpdating = oldScreen
    Exit Sub
Failed:
    problem = Err.Description
    Application.ScreenUpdating = oldScreen
    MsgBox "操作未完成：" & problem, vbExclamation
End Sub
