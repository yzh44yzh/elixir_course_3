defmodule BeTeamWeb.AuthController do
  use BeTeamWeb, :controller

  alias BeTeam.Teams

  require Logger

  def sign_in(conn, _params) do
    render(conn, :auth_form, page_title: "Sign In")
  end

  def sign_in_submit(conn, params) do
    with {empl_id, ""} <- Integer.parse(params["token"]),
         {:ok, _empl} <- Teams.get_employee(empl_id) do
      conn
      |> put_session(:user_id, empl_id)
      |> put_flash(:info, "Succesfully logged in")
      |> redirect(to: ~p"/")
    else
      _ ->
        conn
        |> put_flash(:error, "Auth Error")
        |> redirect(to: ~p"/sign_in")
    end
  end

  def sign_out(conn, _params) do
    conn
    |> clear_session()
    |> put_flash(:info, "Logged out")
    |> redirect(to: ~p"/")
  end
end
