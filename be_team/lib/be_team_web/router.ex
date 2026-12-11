defmodule BeTeamWeb.Router do
  use BeTeamWeb, :router

  def get_user_from_session(conn, _options) do
    case get_session(conn, :user_id) do
      nil ->
        conn

      user_id ->
        case BeTeam.Teams.get_employee(user_id) do
          {:ok, empl} -> assign(conn, :current_user, empl)
          :not_found -> conn
        end
    end
  end

  def check_current_user(conn, _options) do
    case conn.assigns do
      %{current_user: _} ->
        conn

      _ ->
        conn
        |> put_flash(:error, "Auth Error")
        |> redirect(to: "/")
        |> halt()
    end
  end

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {BeTeamWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :get_user_from_session
  end

  pipeline :check_auth do
    plug :check_current_user
  end

  scope "/", BeTeamWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/sign_in", AuthController, :sign_in
    post "/sign_in", AuthController, :sign_in_submit
    get "/sign_out", AuthController, :sign_out

    scope "/teams" do
      pipe_through :check_auth

      resources "/", TeamController
    end

    scope "/employees" do
      pipe_through :check_auth

      get "/search", EmployeeController, :search_form
      post "/search", EmployeeController, :search_form_submit
      resources "/", EmployeeController
    end

    scope "/requests" do
      pipe_through :check_auth

      get "/to_me", RequestController, :list_by_receiver
      get "/archive", RequestController, :archive
      resources "/", RequestController, only: [:index, :new, :create, :show, :edit, :update]

      # TODO need post here
      get "/:id/approve", RequestController, :approve
      get "/:id/decline", RequestController, :decline
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", BeTeamWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard in development
  if Application.compile_env(:be_team, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: BeTeamWeb.Telemetry
    end
  end
end
