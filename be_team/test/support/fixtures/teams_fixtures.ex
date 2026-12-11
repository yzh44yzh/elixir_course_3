defmodule BeTeam.TeamsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BeTeam.Teams` context.
  """

  @doc """
  Generate a team.
  """
  def team_fixture(attrs \\ %{}) do
    {:ok, team} =
      attrs
      |> Enum.into(%{
        "name" => Ecto.UUID.generate(),
        "type_id" => 1,
        "description" => "some description"
      })
      |> BeTeam.Teams.create_team()

    team
  end

  @doc """
  Generate a employee.
  """
  def employee_fixture(attrs \\ %{}) do
    team = team_fixture()

    {:ok, employee} =
      attrs
      |> Enum.into(%{
        "first_name" => "some first_name",
        "last_name" => "some last_name",
        "surname" => "some surname",
        "role_ids" => [1],
        "date_of_birth" => ~D[2000-10-10],
        "team_id" => team.id,
        "personal_id" => Ecto.UUID.generate(),
        "description" => "some description"
      })
      |> BeTeam.Teams.create_employee()

    employee
  end
end
