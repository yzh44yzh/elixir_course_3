defmodule BeTeamWeb.PageController do
  use BeTeamWeb, :controller

  def home(conn, _params) do
    # The home page is often custom made,
    # so skip the default app layout.
    render(conn, :home, page_title: "Home")
  end
end
