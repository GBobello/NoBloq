unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Menus,
  System.ImageList, Vcl.ImgList;

type
  TScrollLockThread = class(TThread)
  private
    procedure PressionarScrollLock;
  protected
    procedure Execute; override;
  public
    constructor Create;
  end;


type
  TfrMain = class(TForm)
    TrayIcon: TTrayIcon;
    PopupMenu: TPopupMenu;
    mmIniciar: TMenuItem;
    mmParar: TMenuItem;
    mmSair: TMenuItem;
    ImageList: TImageList;
    procedure FormCreate(Sender: TObject);
    procedure mmPararClick(Sender: TObject);
    procedure mmIniciarClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure mmSairClick(Sender: TObject);
  private
    FThread: TScrollLockThread;
    procedure AtualizarBotoes;
    procedure EncerrarThread;
  public
    { Public declarations }
  end;

var
  frMain: TfrMain;

implementation

{$R *.dfm}

procedure TfrMain.AtualizarBotoes;
begin
  mmIniciar.Visible := FThread = nil;
  mmParar.Visible   := FThread <> nil;
end;

procedure TfrMain.EncerrarThread;
begin
  if FThread <> nil then
  begin
    FThread.Terminate;
    FThread.WaitFor;
    FreeAndNil(FThread);
    AtualizarBotoes;
  end;
end;

procedure TfrMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  EncerrarThread;
end;

procedure TfrMain.FormCreate(Sender: TObject);
begin
  FThread := nil;
  AtualizarBotoes;
  TrayIcon.Visible := True;
  Hide;
end;

procedure TfrMain.mmIniciarClick(Sender: TObject);
begin
  if FThread = nil then
  begin
    FThread := TScrollLockThread.Create;
    AtualizarBotoes;
  end;
end;

procedure TfrMain.mmPararClick(Sender: TObject);
begin
  EncerrarThread;
end;

procedure TfrMain.mmSairClick(Sender: TObject);
begin
  Application.Terminate;
end;

{ TScrollLockThread }

constructor TScrollLockThread.Create;
begin
  inherited Create(False);    // já inicia executando
  FreeOnTerminate := False;   // vamos destruir manualmente
end;

procedure TScrollLockThread.Execute;
const
  INTERVALO_MS = 2 * 60 * 1000; // 2 minutos em ms
var
  Elapsed: Integer;
  Step: Integer;
begin
  // Loop até pedirem para terminar
  while not Terminated do
  begin
    PressionarScrollLock;

    // Dorme em pequenos passos para responder rápido ao Terminate
    Elapsed := 0;
    Step := 200; // ms
    while (Elapsed < INTERVALO_MS) and (not Terminated) do
    begin
      Sleep(Step);
      Inc(Elapsed, Step);
    end;
  end;
end;

procedure TScrollLockThread.PressionarScrollLock;
var
  Inp: array[0..1] of TInput;
begin
  ZeroMemory(@Inp, SizeOf(Inp));

  Inp[0].Itype := INPUT_KEYBOARD;
  Inp[0].ki.wVk := VK_SCROLL;              // Pressiona
  Inp[0].ki.dwFlags := 0;

  Inp[1].Itype := INPUT_KEYBOARD;
  Inp[1].ki.wVk := VK_SCROLL;              // Solta
  Inp[1].ki.dwFlags := KEYEVENTF_KEYUP;

  SendInput(2, Inp[0], SizeOf(TInput));
end;

end.
