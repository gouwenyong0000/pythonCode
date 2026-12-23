Attribute VB_Name = "ToolCalculateRows"
Option Explicit

' 示例：逐行读取商品、数量和单价，计算金额，再一次性写入当前表的新区域。
' 按 Ctrl+M 导入本文件，回到数据表按 Alt+F8，运行 CalculateRows。
' 默认第 1 行为表头。源数据 A:C，结果 E:J，包含标题、明细和合计。
' 只读取源数据，不在原区域写入。输出区已有内容时停止，避免覆盖数据。

' ===== 常用配置：输入为相邻三列，顺序是名称、数量、单价 =====
Private Const FIRST_DATA_ROW As Long = 2    ' 第一条数据的行号
Private Const INPUT_COL As String = "A"     ' 改为 B 就读取 B、C、D 三列
Private Const OUTPUT_CELL As String = "E1"  ' 输出表头左上角，例如 K3
Private Const DECIMALS As Long = 2          ' 每行金额保留的小数位数

Public Sub CalculateRows()
    Dim ws As Worksheet, source As Range, dest As Range, anchor As Range
    Dim firstCol As Long, lastRow As Long, col As Long, candidate As Long
    Dim data As Variant, result() As Variant
    Dim i As Long, rowCount As Long, outRow As Long, sourceRow As Long
    Dim qty As Double, price As Double, amount As Double, total As Double
    Dim valid As Long, invalid As Long, statusText As String

    On Error GoTo Failed
    If Not TypeOf Application.ActiveSheet Is Worksheet Then Exit Sub
    Set ws = Application.ActiveSheet
    firstCol = ws.Columns(INPUT_COL).Column
    Set anchor = ws.Range(OUTPUT_CELL)

    ' 1. 分别从三列底部向上定位，取最大行号。
    ' 即使末行只有数量或单价，仍会读取并标记缺失项。
    ' 如果工作表最底行本身有值，直接使用该行，避免 End(xlUp) 跳过它。
    For col = firstCol To firstCol + 2
        candidate = ws.Rows.Count
        If IsEmpty(ws.Cells(candidate, col).Value2) Then
            candidate = ws.Cells(candidate, col).End(xlUp).Row
        End If
        If candidate > lastRow Then lastRow = candidate
    Next col
    If lastRow < FIRST_DATA_ROW Then
        MsgBox "表头下没有数据。", vbInformation
        Exit Sub
    End If
    Set source = ws.Range(ws.Cells(FIRST_DATA_ROW, firstCol), ws.Cells(lastRow, firstCol + 2))

    ' 2. 一次读取整个矩形区域。即使仅有一行，三列也会返回二维数组。
    ' data(1, 1) 对应 A2，data(1, 2) 对应 B2，data(1, 3) 对应 C2。
    data = source.Value2
    rowCount = UBound(data, 1)
    ReDim result(1 To rowCount + 2, 1 To 6)
    result(1, 1) = "原表行号"
    result(1, 2) = "名称"
    result(1, 3) = "数量"
    result(1, 4) = "单价"
    result(1, 5) = "金额"
    result(1, 6) = "处理结果"
    outRow = 1

    ' 3. For 的上限包含最后一项。中间空行跳过，不提前退出循环。
    ' i 是输入数组下标，sourceRow 是实际行号，outRow 是输出数组下标。
    For i = 1 To rowCount
        sourceRow = FIRST_DATA_ROW + i - 1
        If Not (IsBlankValue(data(i, 1)) And IsBlankValue(data(i, 2)) And IsBlankValue(data(i, 3))) Then
            outRow = outRow + 1
            result(outRow, 1) = sourceRow
            For col = 1 To 3
                result(outRow, col + 1) = SafeValue(data(i, col))
            Next col

            ' 4. 数量和单价可以为零。缺失、错误或非数字不按零计算。
            statusText = ""
            If IsError(data(i, 1)) Or IsBlankValue(data(i, 1)) Then
                statusText = "名称缺失或错误"
            ElseIf Not ReadNumber(data(i, 2), qty) Then
                statusText = "请检查数量"
            ElseIf Not ReadNumber(data(i, 3), price) Then
                statusText = "请检查单价"
            Else
                ' 自定义计算公式：只需修改下一行，例如打九折可用 qty * price * 0.9。
                amount = Application.WorksheetFunction.Round(qty * price, DECIMALS)
                result(outRow, 5) = amount
                total = total + amount
                valid = valid + 1
            End If
            If Len(statusText) > 0 Then
                invalid = invalid + 1
                result(outRow, 6) = statusText
            Else
                result(outRow, 6) = "正常"
            End If
        End If
    Next i

    ' 5. 在循环结束后另起一行汇总，避免把最后一条明细覆盖成合计。
    ' 有些公式返回空字符串，物理末行可能晚于最后一条有效明细。
    If outRow = 1 Then
        MsgBox "未找到非空明细。", vbInformation
        Exit Sub
    End If
    outRow = outRow + 1
    result(outRow, 2) = "合计"
    result(outRow, 5) = Application.WorksheetFunction.Round(total, DECIMALS)
    result(outRow, 6) = "正常 " & valid & " 行，异常 " & invalid & " 行"

    ' 6. 按实际行数确定输出区域。已有结果、公式或合并单元格均不覆盖。
    If anchor.Row + outRow - 1 > ws.Rows.Count Or anchor.Column + 5 > ws.Columns.Count Then
        MsgBox "输出区域超出工作表，请调整 OUTPUT_CELL。", vbExclamation
        Exit Sub
    End If
    Set dest = anchor.Resize(outRow, 6)
    If Not Application.Intersect(dest, source) Is Nothing Then GoTo Occupied
    If Application.CountA(dest) > 0 Then GoTo Occupied
    If IsNull(dest.MergeCells) Then GoTo Occupied
    If dest.MergeCells Then GoTo Occupied

    ' 目标区域只接收数组左上角的实际行数，跳过空行后没有多余尾行。
    dest.Value2 = result
    With dest.Rows(1)
        .Interior.Color = RGB(36, 80, 110)
        .Font.Color = vbWhite
        .Font.Bold = True
    End With
    With dest.Rows(outRow)
        .Interior.Color = RGB(220, 240, 225)
        .Font.Bold = True
    End With
    dest.Columns(5).NumberFormat = "0" & IIf(DECIMALS > 0, "." & String$(DECIMALS, "0"), "")
    MsgBox "已读取至第 " & lastRow & " 行，结果写入 " & dest.Address(False, False) & vbCrLf & result(outRow, 6), vbInformation
    Exit Sub
Occupied:
    MsgBox dest.Address(False, False) & " 与源数据重叠、已有内容或含合并单元格。请将 OUTPUT_CELL 改到空白位置。", vbExclamation
    Exit Sub
Failed:
    MsgBox "操作未完成：" & Err.Description, vbExclamation
End Sub

' 错误值属于需要检查的数据。空字符串和仅含普通空格的文本按空白处理。
Private Function IsBlankValue(ByVal v As Variant) As Boolean
    If IsError(v) Then Exit Function
    IsBlankValue = (Len(Trim$(CStr(v))) = 0)
End Function

' 允许数字文本。先排除错误值，再转换，避免出现类型不匹配。
Private Function ReadNumber(ByVal v As Variant, ByRef numberOut As Double) As Boolean
    If IsError(v) Then Exit Function
    If IsBlankValue(v) Then Exit Function
    If Not IsNumeric(v) Then Exit Function
    numberOut = CDbl(v)
    ReadNumber = True
End Function

' 文本加前导单引号，保护编号中的前导零，避免等号开头的文本被解释成公式。
Private Function SafeValue(ByVal v As Variant) As Variant
    If VarType(v) = vbString Then
        If Len(v) > 0 Then v = "'" & v
    End If
    SafeValue = v
End Function
