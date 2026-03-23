Option Explicit
Dim valUserIn
Dim objShell, RegLocate, RegLocate1
Set objShell = WScript.CreateObject("WScript.Shell")

On Error Resume Next
valUserIn = MsgBox("Use a proxy server?", 4, "Proxy Select")

If valUserIn = vbYes Then
    ' Настройка системного прокси (Internet Explorer / Windows)
    RegLocate = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ProxyServer"
    objShell.RegWrite RegLocate, "10.0.64.52:3128", "REG_SZ"
    RegLocate = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ProxyEnable"
    objShell.RegWrite RegLocate, 1, "REG_DWORD"
    
    ' Настройка переменных окружения для curl и игр/приложений
    ' HTTP прокси
    objShell.RegWrite "HKEY_CURRENT_USER\Environment\HTTP_PROXY", "http://10.0.64.52:3128", "REG_SZ"
    objShell.RegWrite "HKEY_CURRENT_USER\Environment\HTTPS_PROXY", "http://10.0.64.52:3128", "REG_SZ"
    objShell.RegWrite "HKEY_CURRENT_USER\Environment\ALL_PROXY", "http://10.0.64.52:3128", "REG_SZ"
    objShell.RegWrite "HKEY_CURRENT_USER\Environment\NO_PROXY", "localhost,127.0.0.1", "REG_SZ"
    
    ' Для некоторых игр и приложений (Steam, Epic Games, etc)
    objShell.RegWrite "HKEY_CURRENT_USER\Environment\CURL_CA_BUNDLE", "", "REG_SZ"
    
    ' Обновляем переменные окружения в текущей сессии
    objShell.Run "cmd.exe /c setx HTTP_PROXY http://10.0.64.52:3128", 0, True
    objShell.Run "cmd.exe /c setx HTTPS_PROXY http://10.0.64.52:3128", 0, True
    objShell.Run "cmd.exe /c setx ALL_PROXY http://10.0.64.52:3128", 0, True
    objShell.Run "cmd.exe /c setx NO_PROXY localhost,127.0.0.1", 0, True
    
    ' Уведомляем о необходимости перезапуска приложений
    MsgBox "Proxy is Enabled" & vbCrLf & vbCrLf & _
           "HTTP_PROXY: http://10.0.64.52:3128" & vbCrLf & _
           "HTTPS_PROXY: http://10.0.64.52:3128" & vbCrLf & vbCrLf & _
           "Note: Restart applications (games, terminal, etc.) for proxy to take effect.", 64, "Proxy Enabled"

Else
    ' Отключаем системный прокси
    RegLocate = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ProxyServer"
    objShell.RegWrite RegLocate, "", "REG_SZ"
    RegLocate = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ProxyEnable"
    objShell.RegWrite RegLocate, 0, "REG_DWORD"
    
    ' Удаляем переменные окружения прокси
    objShell.RegDelete "HKEY_CURRENT_USER\Environment\HTTP_PROXY"
    objShell.RegDelete "HKEY_CURRENT_USER\Environment\HTTPS_PROXY"
    objShell.RegDelete "HKEY_CURRENT_USER\Environment\ALL_PROXY"
    objShell.RegDelete "HKEY_CURRENT_USER\Environment\NO_PROXY"
    
    ' Удаляем через setx (устанавливаем пустые значения)
    objShell.Run "cmd.exe /c setx HTTP_PROXY """"", 0, True
    objShell.Run "cmd.exe /c setx HTTPS_PROXY """"", 0, True
    objShell.Run "cmd.exe /c setx ALL_PROXY """"", 0, True
    objShell.Run "cmd.exe /c setx NO_PROXY """"", 0, True
    
    MsgBox "Proxy is Disabled" & vbCrLf & vbCrLf & _
           "All proxy settings have been removed." & vbCrLf & _
           "Restart applications to apply changes.", 64, "Proxy Disabled"
    
End If

' Уведомляем оболочку Windows об изменении переменных окружения
objShell.Run "cmd.exe /c ""refreshenv""", 0, False

WScript.Quit