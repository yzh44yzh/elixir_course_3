defmodule BeTeamWeb.EmployeeControllerTest do
  use BeTeamWeb.ConnCase

  import BeTeam.TeamsFixtures

  @create_attrs %{
    "first_name" => "some first_name",
    "last_name" => "some last_name",
    "surname" => "some surname",
    "role_ids" => [1],
    "date_of_birth" => ~D[2000-10-10],
    "personal_id" => Ecto.UUID.generate(),
    "description" => "some description"
  }

  @update_attrs %{
    "first_name" => "updated first_name",
    "last_name" => "updated last_name",
    "role_ids" => [2]
  }

  @invalid_attrs %{
    "first_name" => nil
  }

  describe "index without auth" do
    @describetag :no_auth

    test "lists all employees", %{conn: conn} do
      conn = get(conn, ~p"/employees")
      assert html_response(conn, 302) =~ "redirected"
      assert redirected_to(conn) == ~p"/"
    end

    test "create new employee form", %{conn: conn} do
      conn = get(conn, ~p"/employees/new")
      assert html_response(conn, 302) =~ "redirected"
      assert redirected_to(conn) == ~p"/"
    end

    test "search employee form", %{conn: conn} do
      conn = get(conn, ~p"/employees/search")
      assert html_response(conn, 302) =~ "redirected"
      assert redirected_to(conn) == ~p"/"
    end
  end

  describe "index" do
    setup [:session_setup]

    test "lists all employees", %{conn: conn} do
      conn = get(conn, ~p"/employees")
      assert html_response(conn, 200) =~ "Listing Employees"
    end
  end

  describe "new employee" do
    setup [:session_setup]

    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/employees/new")
      assert html_response(conn, 200) =~ "New Employee"
    end
  end

  describe "create employee" do
    setup [:session_setup]

    test "redirects to show when data is valid", %{conn: conn} do
      team = team_fixture()
      attrs = Map.put(@create_attrs, "team_id", team.id)
      conn = post(conn, ~p"/employees", employee: attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/employees/#{id}"

      conn = get(conn, ~p"/employees/#{id}")
      assert html_response(conn, 200) =~ "Employee #{id}"
    end

    test "employee with lead", %{conn: conn} do
      lead = employee_fixture(%{"first_name" => "SUPER", "last_name" => "LEAD"})
      team = team_fixture()

      attrs =
        @create_attrs
        |> Map.put("team_id", team.id)
        |> Map.put("lead_id", lead.id)

      conn = post(conn, ~p"/employees", employee: attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/employees/#{id}"

      conn = get(conn, ~p"/employees/#{id}")
      assert html_response(conn, 200) =~ "SUPER LEAD"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/employees", employee: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Employee"
    end
  end

  describe "edit employee" do
    setup [:create_employee, :session_setup]

    test "renders form for editing chosen employee", %{conn: conn, employee: employee} do
      conn = get(conn, ~p"/employees/#{employee}/edit")
      assert html_response(conn, 200) =~ "Edit Employee"
    end
  end

  describe "update employee" do
    setup [:create_employee, :session_setup]

    test "redirects when data is valid", %{conn: conn, employee: employee} do
      conn = put(conn, ~p"/employees/#{employee}", employee: @update_attrs)
      assert redirected_to(conn) == ~p"/employees/#{employee}"

      conn = get(conn, ~p"/employees/#{employee}")
      assert html_response(conn, 200) =~ "updated first_name"
    end

    test "renders errors when data is invalid", %{conn: conn, employee: employee} do
      conn = put(conn, ~p"/employees/#{employee}", employee: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Employee"
    end
  end

  describe "delete employee" do
    setup [:create_employee, :session_setup]

    test "deletes chosen employee", %{conn: conn, employee: employee} do
      conn = delete(conn, ~p"/employees/#{employee}")
      assert redirected_to(conn) == ~p"/employees"

      assert_error_sent 404, fn ->
        get(conn, ~p"/employees/#{employee}")
      end
    end
  end

  describe "search employee" do
    @describetag :search
    setup [:session_setup]

    test "shows search form", %{conn: conn} do
      conn = get(conn, ~p"/employees/search")
      assert html_response(conn, 200) =~ "Search Employee"
      assert html_response(conn, 200) =~ "Date of Birth From"
    end

    test "shows search results", %{conn: conn} do
      attrs = %{"name" => "Bob"}
      conn = post(conn, ~p"/employees/search", search_employee: attrs)
      assert html_response(conn, 200) =~ "Search Results"
    end

    test "shows search form with errors", %{conn: conn} do
      attrs = %{}
      conn = post(conn, ~p"/employees/search", search_employee: attrs)
      assert html_response(conn, 200) =~ "Search Employee"
      assert html_response(conn, 200) =~ "Filter should not be empty"
      assert html_response(conn, 200) =~ "Date of Birth From"
    end
  end

  defp create_employee(_) do
    employee = employee_fixture()
    %{employee: employee}
  end
end
