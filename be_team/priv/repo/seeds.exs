# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     BeTeam.Repo.insert!(%BeTeam.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias BeTeam.Repo
alias BeTeam.Teams
alias BeTeam.Teams.TeamType
alias BeTeam.Teams.Role
alias BeTeam.Teams.Team
alias BeTeam.Teams.Employee

~w"QA Front Dev DevOps Support BA"
|> Enum.each(fn name ->
  args = %{name: name}
  TeamType.changeset(%TeamType{}, args) |> Repo.insert(on_conflict: :nothing)
end)

~w"Lead Developer QA DevOps Support BA Architect HR Account Manager Lawyer"
|> Enum.each(fn name ->
  Role.changeset(%Role{}, %{name: name})
  |> Repo.insert(on_conflict: :nothing)
end)

create_team = fn attr ->
  {:ok, _} =
    Team.changeset(%Team{}, attr)
    |> Repo.insert(on_conflict: :nothing)

  team = Repo.get_by(Team, name: attr.name)
  team.id
end

team_id1 =
  create_team.(%{
    name: "Team A",
    description: "The best team ever",
    type_id: 1
  })

team_id2 =
  create_team.(%{
    name: "Team B",
    description: "The best team",
    type_id: 2
  })

team_id3 =
  create_team.(%{
    name: "Team C",
    description: "The best team",
    type_id: 3
  })

create_employee = fn attrs ->
  if Repo.get_by(Employee, personal_id: attrs["personal_id"]) == nil do
    roles = Teams.get_roles(attrs["role_ids"])
    attrs = Map.put(attrs, "roles", roles)

    Employee.changeset(%Employee{}, attrs)
    |> Ecto.Changeset.put_assoc(:roles, roles)
    |> Repo.insert()
  end
end

create_employee.(%{
  "first_name" => "Bill",
  "last_name" => "Billov",
  "surname" => "B.",
  "personal_id" => "BB1234",
  "date_of_birth" => "1980-09-10",
  "description" => "The best dev ever",
  "team_id" => team_id1,
  "role_ids" => [1, 2, 6]
})

create_employee.(%{
  "first_name" => "Helen",
  "last_name" => "Helenovich",
  "surname" => "H.",
  "personal_id" => "HH5656",
  "date_of_birth" => "1999-10-15",
  "description" => "The best DevOps ever",
  "team_id" => team_id2,
  "role_ids" => [3, 4, 10]
})

create_employee.(%{
  "first_name" => "Kate",
  "last_name" => "Kotovich",
  "surname" => "K.",
  "personal_id" => "KK3750",
  "date_of_birth" => "2005-03-17",
  "description" => "The best Lead ever",
  "team_id" => team_id3,
  "role_ids" => [1, 2]
})
