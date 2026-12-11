defmodule BeTeamWeb.RequestsControllerTest do
  use BeTeamWeb.ConnCase

  import BeTeam.TeamsFixtures

  describe "create employee" do
    setup [:session_setup]

    test "redirects to show when data is valid", %{conn: conn} do
      receiver = employee_fixture()

      attrs = %{
        "receiver_id" => receiver.id,
        "type" => "day_off",
        "from_date" => "2023-12-20",
        "message" => "I need day off"
      }

      conn = post(conn, ~p"/requests", request: attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/requests/#{id}"

      conn = get(conn, ~p"/requests/#{id}")
      assert html_response(conn, 200) =~ "I need day off"
    end
  end
end
