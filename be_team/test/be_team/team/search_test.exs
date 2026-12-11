defmodule BeTeam.Teams.SearchTest do
  use BeTeam.DataCase

  import BeTeam.TeamsFixtures

  alias BeTeam.Repo
  alias BeTeam.Teams.Employee
  alias BeTeam.Teams.Search

  @moduletag :search

  def to_str_sql(query) do
    Ecto.Adapters.SQL.to_sql(:all, Repo, query)
  end

  describe "generate search query" do
    test "it generates valid base query" do
      {query, params} = Search.base_query() |> to_str_sql()
      assert query =~ "INNER JOIN"
      assert params == []
    end

    test "it generates personal_id query" do
      {query, params} =
        Search.base_query()
        |> Search.search_by_personal_id(nil)
        |> to_str_sql()

      refute query =~ "\"personal_id\" ILIKE"
      assert params == []

      {query, params} =
        Search.base_query()
        |> Search.search_by_personal_id("123")
        |> to_str_sql()

      assert query =~ "\"personal_id\" ILIKE"
      assert params == ["%123%"]
    end

    test "it generates search_by_team query" do
      {query, params} =
        Search.base_query()
        |> Search.search_by_team([])
        |> to_str_sql()

      refute query =~ "\"team_id\" = ANY"
      assert params == []

      {query, params} =
        Search.base_query()
        |> Search.search_by_team([1, 2, 3])
        |> to_str_sql()

      assert query =~ "\"team_id\" = ANY"
      assert params == [[1, 2, 3]]
    end

    test "it generates complex query" do
      {query, params} =
        Search.base_query()
        |> Search.search_by_team([1, 5])
        |> Search.search_by_role([2, 3])
        |> Search.search_by_date_of_birth_to(~D[2012-10-10])
        |> to_str_sql()

      assert query =~ "\"team_id\" = ANY"
      assert query =~ "\"role_id\" = ANY"
      assert query =~ "\"date_of_birth\" <="
      assert params == [[1, 5], [2, 3], ~D[2012-10-10]]
    end
  end

  describe "find employees" do
    test "it finds employee by name" do
      name1 = Ecto.UUID.generate()
      name2 = Ecto.UUID.generate()
      employee_fixture(%{"first_name" => name1})
      employee_fixture(%{"first_name" => name2})

      {:ok, [%Employee{first_name: name1}]} = Search.search(%{"name" => name1})
      {:ok, [%Employee{first_name: name2}]} = Search.search(%{"name" => name2})

      {:ok, result} = Search.search(%{"name" => name1 <> " " <> name2})
      names = Enum.map(result, fn empl -> empl.first_name end)

      assert name1 in names
      assert name2 in names
    end
  end
end
