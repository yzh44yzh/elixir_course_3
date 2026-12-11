defmodule BeTeamWeb.ConnCase do
  @moduledoc """
  This module defines the test case to be used by
  tests that require setting up a connection.

  Such tests rely on `Phoenix.ConnTest` and also
  import other functionality to make it easier
  to build common data structures and query the data layer.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use BeTeamWeb.ConnCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      # The default endpoint for testing
      @endpoint BeTeamWeb.Endpoint

      use BeTeamWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import BeTeamWeb.ConnCase

      def session_setup(%{conn: conn} = state) do
        employee = BeTeam.TeamsFixtures.employee_fixture()

        conn
        |> Plug.Test.init_test_session(%{})
        |> put_session(:user_id, employee.id)
        |> then(fn new_conn -> %{state | conn: new_conn} end)
      end
    end
  end

  setup tags do
    BeTeam.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
