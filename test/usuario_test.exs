defmodule Emergencia.UsuarioTest do
  use ExUnit.Case

  test "crea un usuario válido" do
    assert {:ok, usuario} =
             Emergencia.Usuario.crear(
               "prueba_usuario",
               "1234",
               "Usuario Prueba",
               :coordinador,
               "Zona 1"
             )

    assert usuario.username == "prueba_usuario"
    assert usuario.rol == :coordinador
  end

  test "rechaza un rol inválido" do
    assert {:error, :rol_invalido} =
             Emergencia.Usuario.crear(
               "otro_usuario",
               "1234",
               "Otro Usuario",
               :estudiante,
               "Zona 1"
             )
  end

  test "coordinador puede gestionar zonas" do
    usuario = %Emergencia.Usuario{
      username: "coordinador",
      rol: :coordinador
    }

    assert Emergencia.Usuario.puede_realizar?(
             usuario,
             :gestionar_zonas
           )
  end

  test "ciudadano no puede gestionar zonas" do
    usuario = %Emergencia.Usuario{
      username: "ciudadano",
      rol: :ciudadano
    }

    refute Emergencia.Usuario.puede_realizar?(
             usuario,
             :gestionar_zonas
           )
  end
end
