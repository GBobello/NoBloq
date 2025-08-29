program NoBloq;

uses
  Vcl.Forms,
  uMain in 'src\uMain.pas' {frMain};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := False; // não aparece na barra de tarefas
  Application.ShowMainForm := False;      // não mostra a janela
  Application.CreateForm(TfrMain, frMain);
  Application.Run;
end.
