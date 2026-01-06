unit CriptopayAsync;

{
  Exemplo de uso do CLI criptopay em Delphi

  Este unit fornece funções para criptografia 3DES e geração de RMAC
  chamando o binário criptopay de forma síncrona.
}

interface

uses
  System.SysUtils, System.Classes, System.Threading;

type
  ECriptopayError = class(Exception);

  TCriptopay = class
  public
    class function Encrypt3DES(const CardNumber: string; const Key: string = ''): string;
    class function GenerateRMAC(const Payload: string; const Key: string = ''): string;
  end;

implementation

uses
  Winapi.Windows;

function ExecuteCommand(const Command: string; const Args: array of string;
  const EnvVars: array of string): string;
var
  SI: TStartupInfo;
  PI: TProcessInformation;
  SA: TSecurityAttributes;
  StdOutPipeRead, StdOutPipeWrite: THandle;
  WasOK: Boolean;
  Buffer: array[0..4095] of AnsiChar;
  BytesRead: Cardinal;
  CommandLine: string;
  I: Integer;
  WorkingDir: PChar;
  Environment: PChar;
  EnvBlock: string;
begin
  Result := '';

  // Criar pipe para stdout
  SA.nLength := SizeOf(TSecurityAttributes);
  SA.bInheritHandle := True;
  SA.lpSecurityDescriptor := nil;

  if not CreatePipe(StdOutPipeRead, StdOutPipeWrite, @SA, 0) then
    raise ECriptopayError.Create('Erro ao criar pipe');

  try
    // Preparar variáveis de ambiente
    if Length(EnvVars) > 0 then
    begin
      EnvBlock := '';
      for I := 0 to Length(EnvVars) - 1 do
        EnvBlock := EnvBlock + EnvVars[I] + #0;
      EnvBlock := EnvBlock + #0;
      Environment := PChar(EnvBlock);
    end
    else
      Environment := nil;

    // Preparar comando
    CommandLine := Command;
    for I := 0 to Length(Args) - 1 do
      CommandLine := CommandLine + ' ' + Args[I];

    // Configurar STARTUPINFO
    FillChar(SI, SizeOf(TStartupInfo), 0);
    SI.cb := SizeOf(TStartupInfo);
    SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
    SI.wShowWindow := SW_HIDE;
    SI.hStdInput := GetStdHandle(STD_INPUT_HANDLE);
    SI.hStdOutput := StdOutPipeWrite;
    SI.hStdError := StdOutPipeWrite;

    WorkingDir := nil;

    // Criar processo
    WasOK := CreateProcess(nil, PChar(CommandLine), nil, nil, True,
      CREATE_NO_WINDOW or NORMAL_PRIORITY_CLASS, Environment, WorkingDir, SI, PI);

    CloseHandle(StdOutPipeWrite);

    if not WasOK then
      raise ECriptopayError.Create('Erro ao executar criptopay');

    try
      // Ler stdout
      repeat
        WasOK := ReadFile(StdOutPipeRead, Buffer, SizeOf(Buffer), BytesRead, nil);
        if BytesRead > 0 then
          Result := Result + Copy(string(Buffer), 1, BytesRead);
      until not WasOK or (BytesRead = 0);

      // Aguardar processo terminar
      WaitForSingleObject(PI.hProcess, INFINITE);

    finally
      CloseHandle(PI.hThread);
      CloseHandle(PI.hProcess);
    end;

  finally
    CloseHandle(StdOutPipeRead);
  end;

  Result := Trim(Result);
end;

class function TCriptopay.Encrypt3DES(const CardNumber: string; const Key: string = ''): string;
var
  EnvVars: array of string;
begin
  if Key <> '' then
  begin
    SetLength(EnvVars, 1);
    EnvVars[0] := 'CRIPTOPAY_KEY_3DES=' + Key;
    Result := ExecuteCommand('criptopay', ['-op', '3des', CardNumber], EnvVars);
  end
  else
    Result := ExecuteCommand('criptopay', ['-op', '3des', CardNumber], []);
end;

class function TCriptopay.GenerateRMAC(const Payload: string; const Key: string = ''): string;
var
  EnvVars: array of string;
begin
  if Key <> '' then
  begin
    SetLength(EnvVars, 1);
    EnvVars[0] := 'CRIPTOPAY_KEY_RMAC=' + Key;
    Result := ExecuteCommand('criptopay', ['-op', 'rmac', Payload], EnvVars);
  end
  else
    Result := ExecuteCommand('criptopay', ['-op', 'rmac', Payload], []);
end;

end.
