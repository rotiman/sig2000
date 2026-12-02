unit Sig.Portal.Http;

interface

uses
  System.SysUtils;

type
  TRespostaHttp = record
    StatusCode: Integer;
    Corpo: string;
    Erro: string;
  end;

  IPortalHttp = interface
    ['{0E8B1B9C-7A41-4C55-9C7B-6F2E1D3A8B10}']
    function Enviar(const AMetodo, AUrl, ACorpoJson, ABearer: string): TRespostaHttp;
  end;

  TPortalHttpNativo = class(TInterfacedObject, IPortalHttp)
  private
    FTempoLimiteMs: Integer;
  public
    constructor Create(ATempoLimiteMs: Integer);
    function Enviar(const AMetodo, AUrl, ACorpoJson, ABearer: string): TRespostaHttp;
  end;

implementation

uses
  System.Classes, System.NetConsts, System.Net.HttpClient, System.Net.URLClient;

constructor TPortalHttpNativo.Create(ATempoLimiteMs: Integer);
begin
  inherited Create;
  if ATempoLimiteMs <= 0 then
    ATempoLimiteMs := 15000;
  FTempoLimiteMs := ATempoLimiteMs;
end;

function TPortalHttpNativo.Enviar(const AMetodo, AUrl, ACorpoJson, ABearer: string): TRespostaHttp;
var
  Cliente: THTTPClient;
  Cabecalhos: TNetHeaders;
  Corpo: TBytesStream;
  Resposta: IHTTPResponse;
begin
  Result := Default(TRespostaHttp);
  Corpo := nil;
  Cliente := THTTPClient.Create;
  try
    try
      Cliente.ConnectionTimeout := FTempoLimiteMs;
      Cliente.SendTimeout := FTempoLimiteMs;
      Cliente.ResponseTimeout := FTempoLimiteMs;
      Cliente.Accept := 'application/json';
      Cliente.UserAgent := 'SIG2000-Importador/1.0';

      Cabecalhos := [];
      if ABearer <> '' then
        Cabecalhos := Cabecalhos + [TNetHeader.Create('Authorization', 'Bearer ' + ABearer)];

      if SameText(AMetodo, 'POST') then
      begin
        Cabecalhos := Cabecalhos + [TNetHeader.Create('Content-Type', 'application/json')];
        Corpo := TBytesStream.Create(TEncoding.UTF8.GetBytes(ACorpoJson));
        Resposta := Cliente.Post(AUrl, Corpo, nil, Cabecalhos);
      end
      else
        Resposta := Cliente.Get(AUrl, nil, Cabecalhos);

      Result.StatusCode := Resposta.StatusCode;
      Result.Corpo := Resposta.ContentAsString(TEncoding.UTF8);
    except
      on E: Exception do
      begin
        Result.StatusCode := 0;
        Result.Corpo := '';
        Result.Erro := Trim(E.Message.Replace(#13#10, ' ').Replace(#10, ' '));
      end;
    end;
  finally
    Corpo.Free;
    Cliente.Free;
  end;
end;

end.
