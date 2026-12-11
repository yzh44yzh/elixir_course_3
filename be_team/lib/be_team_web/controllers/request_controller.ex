defmodule BeTeamWeb.RequestController do
  use BeTeamWeb, :controller

  alias BeTeam.Requests
  alias BeTeam.Requests.Request

  require Logger

  def belongs_to_sender_or_receiver(conn, _) do
    with {request_id, ""} <- Integer.parse(conn.path_params["id"]),
         %Request{sender_id: sid, receiver_id: rid} <- Requests.get_request!(request_id),
         true <- conn.assigns.current_user.id in [sid, rid] do
      conn
    else
      _ ->
        conn
        |> put_flash(:error, "Forbidden")
        |> redirect(to: "/")
        |> halt()
    end
  end

  def belongs_to_sender(conn, _) do
    with {request_id, ""} <- Integer.parse(conn.path_params["id"]),
         %Request{sender_id: sender_id} <- Requests.get_request!(request_id),
         ^sender_id <- conn.assigns.current_user.id do
      conn
    else
      _ ->
        conn
        |> put_flash(:error, "Forbidden")
        |> redirect(to: "/")
        |> halt()
    end
  end

  def initial_status?(conn, _) do
    with {request_id, ""} <- Integer.parse(conn.path_params["id"]),
         %Request{status: "initial"} <- Requests.get_request!(request_id) do
      conn
    else
      _ ->
        conn
        |> put_flash(:error, "Can't edit Request")
        |> redirect(to: "/")
        |> halt()
    end
  end

  plug :belongs_to_sender when action in [:edit, :update]
  plug :initial_status? when action in [:edit, :update]
  plug :belongs_to_sender_or_receiver when action in [:show]

  def index(conn, _) do
    requests =
      Requests.list_requests_by_sender(
        conn.assigns.current_user.id,
        [:receiver]
      )

    render(conn, :list_from_sender, requests: requests, page_title: "Requests . From Me")
  end

  def list_by_receiver(conn, _) do
    requests =
      Requests.list_requests_by_receiver(
        conn.assigns.current_user.id,
        [:sender]
      )

    render(conn, :list_to_receiver, requests: requests, page_title: "Requests . To Me")
  end

  def archive(conn, _) do
    requests = Requests.archive(conn.assigns.current_user.id, [:sender])

    render(conn, :archive, requests: requests, page_title: "Requests . Archive")
  end

  def new(conn, _) do
    changeset = Requests.empty_request(%Request{})

    render(conn, :new,
      changeset: changeset,
      current_user: conn.assigns.current_user,
      page_title: "Requests . New"
    )
  end

  def create(conn, params) do
    case Requests.create_request(params, conn.assigns.current_user.id) do
      {:ok, request} ->
        conn
        |> put_flash(:info, "Requests created successfully.")
        |> redirect(to: ~p"/requests/#{request}")

      {:error, changeset} ->
        render(conn, :new, changeset: changeset, page_title: "Requests . New")
    end
  end

  def edit(conn, %{"id" => id}) do
    request = Requests.get_request!(id)
    changeset = Requests.change_request(request)
    render(conn, :edit, request: request, changeset: changeset, page_title: "Requests . Edit")
  end

  def update(conn, %{"id" => id, "request" => request_params}) do
    dbg(request_params)
    request = Requests.get_request!(id)

    case Requests.update_request(request, request_params) do
      {:ok, request} ->
        conn
        |> put_flash(:info, "Request updated successfully.")
        |> redirect(to: ~p"/requests/#{request}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, request: request, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    request = Requests.get_request!(id, [:receiver])

    allow_edit = request.status == "initial" and conn.assigns.current_user.id == request.sender_id
    allow_approve = conn.assigns.current_user.id == request.receiver_id

    render(conn, :show,
      request: request,
      allow_edit: allow_edit,
      allow_approve: allow_approve,
      page_title: "Request . #{id}"
    )
  end

  def approve(conn, %{"id" => id}) do
    change_status(conn, id, "approved")
  end

  def decline(conn, %{"id" => id}) do
    change_status(conn, id, "declined")
  end

  defp change_status(conn, request_id, new_status) do
    case Requests.get_request(request_id) do
      nil ->
        conn
        |> put_flash(:error, "Invalid Request.")
        |> redirect(to: ~p"/requests/to_me")

      request when request.receiver_id == conn.assigns.current_user.id ->
        {:ok, _} = Requests.change_status(request, new_status)

        conn
        |> put_flash(:info, "Request updated succefully.")
        |> redirect(to: ~p"/requests/#{request_id}")

      _request ->
        conn
        |> put_flash(:error, "Forbidden.")
        |> redirect(to: ~p"/requests/to_me")
    end
  end
end
