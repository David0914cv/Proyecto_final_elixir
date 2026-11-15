defmodule Emergencia.InicioTest do
  use ExUnit.Case, async: false

  test "la aplicación inicia los siete servidores supervisados" do
    assert is_pid(Process.whereis(Emergencia.Supervisor))

    servidores = [
      Emergencia.UsuarioServer,
      Emergencia.ZonaServer,
      Emergencia.NecesidadServer,
      Emergencia.RecursoServer,
      Emergencia.PersonaServer,
      Emergencia.MascotaServer,
      Emergencia.AlbergueServer
    ]

    hijos = Supervisor.which_children(Emergencia.Supervisor)

    assert length(hijos) == 7

    for servidor <- servidores do
      pid = Process.whereis(servidor)

      assert is_pid(pid)
      assert Process.alive?(pid)

      assert Enum.any?(hijos, fn {id, hijo, tipo, _modulos} ->
               id == servidor and
                 hijo == pid and
                 tipo == :worker
             end)
    end
  end

  test "UsuarioServer inicia con un mapa vacío" do
    estado =
      Emergencia.UsuarioServer
      |> Process.whereis()
      |> :sys.get_state()

    assert estado == %{}
  end

  test "ZonaServer inicia con un mapa vacío" do
    estado =
      Emergencia.ZonaServer
      |> Process.whereis()
      |> :sys.get_state()

    assert estado == %{}
  end

  test "NecesidadServer inicia correctamente" do
    estado =
      Emergencia.NecesidadServer
      |> Process.whereis()
      |> :sys.get_state()

    assert is_integer(estado.contador)
    assert estado.contador >= 0
    assert is_map(estado.necesidades)

    assert estado.recurso_server ==
             Emergencia.RecursoServer
  end

  test "PersonaServer contiene personas y mensajes" do
    estado =
      Emergencia.PersonaServer
      |> Process.whereis()
      |> :sys.get_state()

    assert estado.personas == %{}
    assert estado.mensajes == %{}
  end
end
