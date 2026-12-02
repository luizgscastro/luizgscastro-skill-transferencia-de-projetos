Attribute VB_Name = "Modulo1"
' ============================================================================
' Controle de Horas Extras - unidade de exemplo
' Modulo1 - consolidacao e validacao dos apontamentos
' Exportado do editor VBA em 20/07/2026 (arquivo original: controle-horas.xlsm)
'
' Gatilho: botao "Consolidar" na aba Entrada -> ConsolidarApontamentos
' NAO existe evento Workbook_Open; nada roda sozinho ao abrir o arquivo.
' ============================================================================
Option Explicit

Public Const LINHA_MODELO As Long = 2      ' Entrada!2 = linha-modelo (matricula 000000)
Public Const PRIMEIRA_LINHA As Long = 3    ' dados da Entrada comecam aqui
Public Const TETO_HE_DIA As Double = 2     ' espelha o parametro Calculo!L10

' ----------------------------------------------------------------------------
' Ultima linha preenchida da coluna A de uma aba.
' ----------------------------------------------------------------------------
Private Function UltimaLinha(ws As Worksheet) As Long
    UltimaLinha = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
End Function

' ----------------------------------------------------------------------------
' ValidarEntrada
' Percorre a aba Entrada e devolve o numero de problemas encontrados.
' Regras checadas:
'   - matricula no formato "A-" + 4 digitos (NAO confere se existe de fato)
'   - tipo_dia em (UTIL, SABADO, DOM_FER)
'   - horas_extras entre 0 e 12
'   - horas_noturnas nunca maior que horas_extras + 8
'   - linha acima do teto diario exige justificativa preenchida
' ----------------------------------------------------------------------------
Public Function ValidarEntrada(Optional ByVal mostrarAviso As Boolean = True) As Long
    Dim ws As Worksheet, i As Long, ult As Long, problemas As Long
    Dim msg As String, mat As String, td As String
    Dim he As Double, hn As Double

    Set ws = ThisWorkbook.Worksheets("Entrada")
    ult = UltimaLinha(ws)
    problemas = 0
    msg = ""

    For i = PRIMEIRA_LINHA To ult
        mat = Trim$(CStr(ws.Cells(i, 1).Value))
        If mat = "" Then GoTo ProximaLinha

        td = UCase$(Trim$(CStr(ws.Cells(i, 3).Value)))
        he = Val(ws.Cells(i, 4).Value)
        hn = Val(ws.Cells(i, 5).Value)

        If Not (Left$(mat, 2) = "A-" And Len(mat) = 6 And IsNumeric(Mid$(mat, 3))) Then
            problemas = problemas + 1
            msg = msg & "Linha " & i & ": matricula fora do padrao A-0000 (" & mat & ")" & vbCrLf
        End If

        If td <> "UTIL" And td <> "SABADO" And td <> "DOM_FER" Then
            problemas = problemas + 1
            msg = msg & "Linha " & i & ": tipo_dia invalido (" & td & ")" & vbCrLf
        End If

        If he < 0 Or he > 12 Then
            problemas = problemas + 1
            msg = msg & "Linha " & i & ": horas_extras fora da faixa 0-12" & vbCrLf
        End If

        If hn > he + 8 Then
            problemas = problemas + 1
            msg = msg & "Linha " & i & ": horas_noturnas incoerentes com horas_extras" & vbCrLf
        End If

        If he > TETO_HE_DIA And Trim$(CStr(ws.Cells(i, 6).Value)) = "" Then
            problemas = problemas + 1
            msg = msg & "Linha " & i & ": acima de " & TETO_HE_DIA & "h sem justificativa" & vbCrLf
        End If
ProximaLinha:
    Next i

    If mostrarAviso And problemas > 0 Then
        MsgBox "Validacao encontrou " & problemas & " problema(s):" & vbCrLf & vbCrLf & msg, _
               vbExclamation, "Controle de Horas - unidade de exemplo"
    End If

    ValidarEntrada = problemas
End Function

' ----------------------------------------------------------------------------
' ConsolidarApontamentos
' 1. valida a Entrada (aborta se houver problema)
' 2. estende as formulas da aba Calculo para cobrir todas as linhas da Entrada,
'    copiando a linha 2 de Calculo (que corresponde a Entrada!3) para baixo
' 3. leva o usuario para a aba Resumo
'
' A linha-modelo (Entrada!2) NAO entra no Calculo: e so referencia de formato.
' Se ela for apagada, PRIMEIRA_LINHA passa a apontar para dado real e a
' consolidacao perde a primeira linha de apontamento.
' ----------------------------------------------------------------------------
Public Sub ConsolidarApontamentos()
    Dim wsE As Worksheet, wsC As Worksheet
    Dim ultE As Long, linhasDados As Long, ultC As Long

    If ValidarEntrada(True) > 0 Then
        MsgBox "Consolidacao abortada. Corrija a Entrada e rode de novo.", _
               vbCritical, "Controle de Horas - unidade de exemplo"
        Exit Sub
    End If

    Set wsE = ThisWorkbook.Worksheets("Entrada")
    Set wsC = ThisWorkbook.Worksheets("Calculo")

    ultE = UltimaLinha(wsE)
    linhasDados = ultE - PRIMEIRA_LINHA + 1
    If linhasDados <= 0 Then
        MsgBox "Nenhum apontamento na aba Entrada (dados comecam na linha " & _
               PRIMEIRA_LINHA & ").", vbInformation, "Controle de Horas"
        Exit Sub
    End If

    Application.ScreenUpdating = False

    ' limpa o corpo antigo do Calculo (colunas A:J apenas - K:L sao os parametros)
    ultC = UltimaLinha(wsC)
    If ultC > 2 Then wsC.Range("A3:J" & ultC).ClearContents

    ' replica a linha 2 (modelo de formulas) para as demais linhas de dados
    If linhasDados > 1 Then
        wsC.Range("A2:J2").Copy _
            Destination:=wsC.Range("A3:J" & (linhasDados + 1))
    End If

    Application.CutCopyMode = False
    ThisWorkbook.Worksheets("Resumo").Activate
    Application.ScreenUpdating = True

    MsgBox linhasDados & " apontamento(s) consolidado(s). Confira a aba Resumo.", _
           vbInformation, "Controle de Horas - unidade de exemplo"
End Sub

' ----------------------------------------------------------------------------
' LimparApontamentos
' Zera os apontamentos da Entrada preservando cabecalho e linha-modelo.
' Usar no inicio de cada ciclo 21-20.
' ----------------------------------------------------------------------------
Public Sub LimparApontamentos()
    Dim wsE As Worksheet, ult As Long

    If MsgBox("Apagar todos os apontamentos da aba Entrada?" & vbCrLf & _
              "A linha-modelo (linha " & LINHA_MODELO & ") sera preservada.", _
              vbYesNo + vbQuestion, "Controle de Horas") <> vbYes Then Exit Sub

    Set wsE = ThisWorkbook.Worksheets("Entrada")
    ult = UltimaLinha(wsE)
    If ult >= PRIMEIRA_LINHA Then wsE.Range("A" & PRIMEIRA_LINHA & ":F" & ult).ClearContents
End Sub
