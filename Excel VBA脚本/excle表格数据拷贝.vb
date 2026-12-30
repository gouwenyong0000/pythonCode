
' 这个函数将源表格的数据复制到目标表格中。
Sub CopyDataByTableName()
    Dim wb As Workbook
    Dim srcSheet As Worksheet
    Dim tgtSheet As Worksheet
    Dim srcTable As ListObject
    Dim tgtTable As ListObject
    Dim srcData As Range

    Set wb = ThisWorkbook

    ' 根据工作表名称获取对应的工作表
    Set srcSheet = wb.Sheets("Sheet1")   ' 源工作表
    Set tgtSheet = wb.Sheets("Sheet1")   ' 目标工作表

    ' 通过表格名称获取 ListObject 对象 【公式选项卡 -> 定义名称 -> 名称管理器】
    Set srcTable = srcSheet.ListObjects("表1")
    Set tgtTable = tgtSheet.ListObjects("表2")

    ' 检查源表格是否有数据
    If srcTable.DataBodyRange Is Nothing Then
        MsgBox "源表格 " & srcTable.Name & " 中没有数据。"
        Exit Sub
    Else
        Set srcData = srcTable.DataBodyRange
    End If

    ' 如果目标表格已有数据，则先清除
    If Not tgtTable.DataBodyRange Is Nothing Then
        tgtTable.DataBodyRange.ClearContents
    End If

    ' 确保目标表格有足够的行来容纳源数据
    If tgtTable.ListRows.Count < srcData.Rows.Count Then
        Do While tgtTable.ListRows.Count < srcData.Rows.Count
            tgtTable.ListRows.Add
        Loop
    End If

    ' 将源表格的数据复制到目标表格的起始位置
    ' 使用循环复制数据
    Dim i As Long, j As Long
    For i = 1 To srcData.Rows.Count
        For j = 1 To srcData.Columns.Count
            tgtTable.DataBodyRange.Cells(i, j).Value = srcData.Cells(i, j).Value
        Next j
    Next i

    MsgBox "数据复制完成！"
End Sub