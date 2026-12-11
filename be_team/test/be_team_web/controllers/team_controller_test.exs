defmodule BeTeamWeb.TeamControllerTest do
  use BeTeamWeb.ConnCase

  import BeTeam.TeamsFixtures

  @create_attrs %{
    "name" => "some name",
    "type_id" => 1,
    "description" => "some description"
  }

  @update_attrs %{
    "name" => "changed name",
    "type_id" => 2,
    "description" => "changed description"
  }

  @invalid_attrs %{
    "name" => nil,
    "type_id" => nil,
    "description" => nil
  }

  describe "index without auth" do
    @describetag :no_auth

    test "lists all teams", %{conn: conn} do
      conn = get(conn, ~p"/teams")
      assert html_response(conn, 302) =~ "redirected"
      assert redirected_to(conn) == ~p"/"
    end

    test "create new team form", %{conn: conn} do
      conn = get(conn, ~p"/teams/new")
      assert html_response(conn, 302) =~ "redirected"
      assert redirected_to(conn) == ~p"/"
    end
  end

  describe "index" do
    setup [:session_setup]

    test "lists all teams", %{conn: conn} do
      conn = get(conn, ~p"/teams")
      assert html_response(conn, 200) =~ "Listing Teams"
    end
  end

  describe "new team" do
    setup [:session_setup]

    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/teams/new")
      assert html_response(conn, 200) =~ "New Team"
    end
  end

  describe "create team" do
    setup [:session_setup]

    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/teams", team: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/teams/#{id}"

      conn = get(conn, ~p"/teams/#{id}")
      assert html_response(conn, 200) =~ "Team #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/teams", team: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Team"
    end
  end

  describe "edit team" do
    setup [:create_team, :session_setup]

    test "renders form for editing chosen team", %{conn: conn, team: team} do
      conn = get(conn, ~p"/teams/#{team}/edit")
      assert html_response(conn, 200) =~ "Edit Team"
    end
  end

  describe "update team" do
    setup [:create_team, :session_setup]

    test "redirects when data is valid", %{conn: conn, team: team} do
      conn = put(conn, ~p"/teams/#{team}", team: @update_attrs)
      assert redirected_to(conn) == ~p"/teams/#{team}"

      conn = get(conn, ~p"/teams/#{team}")
      assert html_response(conn, 200) =~ "changed description"
    end

    test "renders errors when data is invalid", %{conn: conn, team: team} do
      conn = put(conn, ~p"/teams/#{team}", team: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Team"
    end
  end

  describe "delete team" do
    setup [:create_team, :session_setup]

    test "deletes chosen team", %{conn: conn, team: team} do
      conn = delete(conn, ~p"/teams/#{team}")
      assert redirected_to(conn) == ~p"/teams"

      assert_error_sent 404, fn ->
        get(conn, ~p"/teams/#{team}")
      end
    end
  end

  defp create_team(_) do
    team = team_fixture()
    %{team: team}
  end
end
