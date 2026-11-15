defmodule Emergencia.UsuarioServer do
  @moduledoc "Proceso que mantiene los datos de usuario en memoria."

  use GenServer

  def start_link(_opts \\ []) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    {:ok, %{}}
  end

  def registrar(username, contrasena, nombre, rol, zona) do
    GenServer.call(
      __MODULE__,
      {:registrar, username, contrasena, nombre, rol, zona}
    )
  end

  def buscar(username) do
    GenServer.call(__MODULE__, {:buscar, username})
  end

  def listar do
    GenServer.call(__MODULE__, :listar)
  end

  def conectar(username, contrasena) do
    GenServer.call(__MODULE__, {:conectar, username, contrasena})
  end

  @doc "Conecta al usuario o lo registra automáticamente si no existe."
  def conectar_o_registrar(username, contrasena, nombre, rol, zona) do
    GenServer.call(
      __MODULE__,
      {:conectar_o_registrar, username, contrasena, nombre, rol, zona}
    )
  end

  def desconectar(username) do
    GenServer.call(__MODULE__, {:desconectar, username})
  end

  def autorizar(username, accion) do
    GenServer.call(__MODULE__, {:autorizar, username, accion})
  end

  def registrar_actividad(username, descripcion) do
    GenServer.call(
      __MODULE__,
      {:registrar_actividad, username, descripcion}
    )
  end

  def listar_actividad(username) do
    GenServer.call(__MODULE__, {:listar_actividad, username})
  end

  @impl true
  def handle_call(
        {:registrar, username, contrasena, nombre, rol, zona},
        _from,
        usuarios
      ) do
    if Map.has_key?(usuarios, username) do
      {:reply, {:error, :usuario_ya_existe}, usuarios}
    else
      case Emergencia.Usuario.crear(
             username,
             contrasena,
             nombre,
             rol,
             zona
           ) do
        {:ok, usuario} ->
          usuario =
            agregar_actividad(
              usuario,
              "Usuario registrado"
            )

          nuevos_usuarios =
            Map.put(usuarios, username, usuario)

          {:reply, {:ok, usuario}, nuevos_usuarios}

        {:error, motivo} ->
          {:reply, {:error, motivo}, usuarios}
      end
    end
  end

  @impl true
  def handle_call(
        {:buscar, username},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        {:reply, {:ok, usuario}, usuarios}
    end
  end

  @impl true
  def handle_call(:listar, _from, usuarios) do
    {:reply, Map.values(usuarios), usuarios}
  end

  @impl true
  def handle_call(
        {:conectar, username, contrasena},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        cond do
          usuario.contrasena != contrasena ->
            {:reply, {:error, :contrasena_incorrecta}, usuarios}

          usuario.conectado ->
            {:reply, {:error, :usuario_ya_conectado}, usuarios}

          true ->
            usuario_conectado =
              %{usuario | conectado: true}
              |> agregar_actividad("Inicio de sesión")

            nuevos_usuarios =
              Map.put(
                usuarios,
                username,
                usuario_conectado
              )

            {:reply, {:ok, usuario_conectado}, nuevos_usuarios}
        end
    end
  end

  @impl true
  def handle_call(
        {:conectar_o_registrar, username, contrasena, nombre, rol, zona},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        case Emergencia.Usuario.crear(
               username,
               contrasena,
               nombre,
               rol,
               zona
             ) do
          {:ok, usuario} ->
            usuario_conectado =
              %{usuario | conectado: true}
              |> agregar_actividad("Usuario registrado automáticamente")
              |> agregar_actividad("Inicio de sesión")

            nuevos_usuarios =
              Map.put(
                usuarios,
                username,
                usuario_conectado
              )

            {:reply, {:ok, usuario_conectado}, nuevos_usuarios}

          {:error, motivo} ->
            {:reply, {:error, motivo}, usuarios}
        end

      usuario ->
        cond do
          usuario.contrasena != contrasena ->
            {:reply, {:error, :contrasena_incorrecta}, usuarios}

          usuario.conectado ->
            {:reply, {:error, :usuario_ya_conectado}, usuarios}

          true ->
            usuario_conectado =
              %{usuario | conectado: true}
              |> agregar_actividad("Inicio de sesión")

            nuevos_usuarios =
              Map.put(
                usuarios,
                username,
                usuario_conectado
              )

            {:reply, {:ok, usuario_conectado}, nuevos_usuarios}
        end
    end
  end

  @impl true
  def handle_call(
        {:desconectar, username},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        if usuario.conectado do
          usuario_desconectado =
            %{usuario | conectado: false}
            |> agregar_actividad("Cierre de sesión")

          nuevos_usuarios =
            Map.put(
              usuarios,
              username,
              usuario_desconectado
            )

          {:reply, {:ok, usuario_desconectado}, nuevos_usuarios}
        else
          {:reply, {:error, :usuario_no_conectado}, usuarios}
        end
    end
  end

  @impl true
  def handle_call(
        {:autorizar, username, accion},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        cond do
          not usuario.conectado ->
            {:reply, {:error, :usuario_no_conectado}, usuarios}

          Emergencia.Usuario.puede_realizar?(usuario, accion) ->
            {:reply, {:ok, :autorizado}, usuarios}

          true ->
            {:reply, {:error, :sin_permisos}, usuarios}
        end
    end
  end

  @impl true
  def handle_call(
        {:registrar_actividad, username, descripcion},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        usuario_actualizado =
          agregar_actividad(usuario, descripcion)

        nuevos_usuarios =
          Map.put(
            usuarios,
            username,
            usuario_actualizado
          )

        {:reply, {:ok, usuario_actualizado}, nuevos_usuarios}
    end
  end

  @impl true
  def handle_call(
        {:listar_actividad, username},
        _from,
        usuarios
      ) do
    case Map.get(usuarios, username) do
      nil ->
        {:reply, {:error, :usuario_no_encontrado}, usuarios}

      usuario ->
        {:reply, {:ok, usuario.actividad}, usuarios}
    end
  end

  defp agregar_actividad(usuario, descripcion) do
    registro = %{
      fecha:
        NaiveDateTime.local_now()
        |> NaiveDateTime.truncate(:second),
      descripcion: descripcion
    }

    %{
      usuario
      | actividad: usuario.actividad ++ [registro]
    }
  end
end
