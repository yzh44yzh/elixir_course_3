defmodule BeTeam.TeamsTest do
  use BeTeam.DataCase

  alias BeTeam.Teams
  alias BeTeam.Repo
  alias BeTeam.Teams.Team
  alias BeTeam.Teams.Role
  alias BeTeam.Teams.Employee

  import BeTeam.TeamsFixtures

  @moduletag :teams

  describe "teams" do
    @invalid_attrs %{
      "description" => nil,
      "name" => nil,
      "type_id" => nil
    }

    test "list_teams/0 returns all teams" do
      team = team_fixture()

      team_names =
        Teams.list_teams()
        |> Enum.map(& &1.name)

      assert team.name in team_names
    end

    test "list_teams/0 preloads team type" do
      team = team_fixture()

      teams = Teams.list_teams([:team_type])
      team_from_db = Enum.find(teams, fn t -> t.name == team.name end)

      assert team.name == team_from_db.name
      %BeTeam.Teams.TeamType{id: _, name: _} = team_from_db.team_type
    end

    test "get_team!/1 returns the team with given id" do
      team = team_fixture()
      assert Teams.get_team!(team.id) == team
    end

    test "get_team!/1 preloads team lead" do
      team = team_fixture()
      team = Repo.preload(team, [:team_lead])
      assert Teams.get_team!(team.id, [:team_lead]) == team
    end

    test "create_team/1 with valid data creates a team" do
      valid_attrs = %{
        "description" => "some description",
        "name" => "some name",
        "type_id" => 1
      }

      assert {:ok, %Team{} = team} = Teams.create_team(valid_attrs)
      assert team.description == "some description"
      assert team.name == "some name"
      assert team.type_id == 1
    end

    test "create_team/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Teams.create_team(@invalid_attrs)
    end

    test "update_team/2 with valid data updates the team" do
      team = team_fixture()

      update_attrs = %{
        "description" => "some updated description",
        "name" => "some updated name",
        "type_id" => 2
      }

      assert {:ok, %Team{} = team} = Teams.update_team(team, update_attrs)
      assert team.description == "some updated description"
      assert team.name == "some updated name"
      assert team.type_id == 2
    end

    test "update_team/2 with invalid data returns error changeset" do
      team = team_fixture()
      assert {:error, %Ecto.Changeset{}} = Teams.update_team(team, @invalid_attrs)
      assert team == Teams.get_team!(team.id)
    end

    test "delete_team/1 deletes the team" do
      team = team_fixture()
      assert {:ok, %Team{}} = Teams.delete_team(team)
      assert_raise Ecto.NoResultsError, fn -> Teams.get_team!(team.id) end
    end

    test "change_team/1 returns a team changeset" do
      team = team_fixture()
      assert %Ecto.Changeset{} = Teams.change_team(team)
    end
  end

  describe "employees" do
    @invalid_attrs %{
      "description" => "some description",
      "first_name" => "some first_name",
      "last_name" => "some last_name",
      "role_ids" => [],
      "date_of_birth" => ~D[2000-10-10],
      "team_id" => 1,
      "personal_id" => Ecto.UUID.generate(),
      "surname" => "some surname"
    }

    test "list_employees/0 returns all employees" do
      employee = employee_fixture()

      personal_ids =
        Teams.list_employees([:roles])
        |> Enum.map(& &1.personal_id)

      assert employee.personal_id in personal_ids
    end

    test "list_employees/0 preloads team" do
      employees = Teams.list_employees([:team])

      [_ | _] = employees

      Enum.each(employees, fn e ->
        %BeTeam.Teams.Team{name: _} = e.team
      end)
    end

    test "get_employee!/1 returns the employee with given id" do
      employee = employee_fixture()
      assert Teams.get_employee!(employee.id, [:roles]) == employee
    end

    test "get_employee!/1 preloads team" do
      employee = employee_fixture()
      employee = Repo.preload(employee, [:team])
      assert Teams.get_employee!(employee.id, [:roles, :team]) == employee
    end

    test "create_employee/1 with valid data creates a employee" do
      team = team_fixture()

      valid_attrs = %{
        "description" => "some description",
        "first_name" => "some first_name",
        "last_name" => "some last_name",
        "role_ids" => [1, 2],
        "date_of_birth" => ~D[2000-10-10],
        "team_id" => team.id,
        "personal_id" => Ecto.UUID.generate(),
        "surname" => "some surname"
      }

      assert {:ok, %Employee{} = employee} = Teams.create_employee(valid_attrs)
      assert employee.description == "some description"
      assert employee.first_name == "some first_name"
      assert employee.last_name == "some last_name"
      [%{id: 1}, %{id: 2}] = Enum.sort(employee.roles)
      assert employee.surname == "some surname"
    end

    test "create_employee with lead" do
      lead = employee_fixture()
      team = team_fixture()

      attrs = %{
        "description" => "some description",
        "first_name" => "some first_name",
        "last_name" => "some last_name",
        "role_ids" => [1, 2],
        "date_of_birth" => ~D[2000-10-10],
        "lead_id" => lead.id,
        "team_id" => team.id,
        "personal_id" => Ecto.UUID.generate(),
        "surname" => "some surname"
      }

      assert {:ok, %Employee{} = employee} = Teams.create_employee(attrs)
      assert employee.first_name == "some first_name"
      assert employee.last_name == "some last_name"
      assert employee.lead_id == lead.id
    end

    test "create_employee/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Teams.create_employee(@invalid_attrs)
    end

    test "update_employee/2 with valid data updates the employee" do
      employee = employee_fixture()

      update_attrs = %{
        "first_name" => "updated first_name",
        "role_ids" => [2, 3],
        "description" => "updated description"
      }

      assert {:ok, %Employee{} = employee} = Teams.update_employee(employee, update_attrs)
      assert employee.description == "updated description"
      assert employee.first_name == "updated first_name"
      assert employee.last_name == "some last_name"
      [%{id: 2}, %{id: 3}] = Enum.sort(employee.roles)
      assert employee.surname == "some surname"
    end

    test "update_employee/2 with invalid data returns error changeset" do
      employee = employee_fixture()
      assert {:error, %Ecto.Changeset{}} = Teams.update_employee(employee, @invalid_attrs)
      assert employee == Teams.get_employee!(employee.id, [:roles])
    end

    test "delete_employee/1 deletes the employee" do
      employee = employee_fixture()
      assert {:ok, %Employee{}} = Teams.delete_employee(employee)
      assert_raise Ecto.NoResultsError, fn -> Teams.get_employee!(employee.id) end
    end

    test "change_employee/1 returns a employee changeset" do
      employee = employee_fixture()
      assert %Ecto.Changeset{} = Teams.change_employee(employee)
    end
  end

  describe "lead employees" do
    @describetag :lead_employees

    setup do
      lead_role = Repo.get_by(Role, name: "Lead")
      role_1 = Repo.get_by(Role, name: "DevOps")
      role_2 = Repo.get_by(Role, name: "BA")

      bob =
        employee_fixture(%{
          "first_name" => "Bob",
          "last_name" => "B",
          "role_ids" => [lead_role.id, role_1.id]
        })

      employee_fixture(%{
        "first_name" => "Bill",
        "last_name" => "B",
        "role_ids" => [role_1.id, role_2.id]
      })

      helen =
        employee_fixture(%{
          "first_name" => "Helen",
          "last_name" => "H",
          "role_ids" => [lead_role.id, role_1.id, role_2.id]
        })

      employee_fixture(%{
        "first_name" => "Kate",
        "last_name" => "K",
        "role_ids" => [role_1.id]
      })

      %{leads: [bob, helen]}
    end

    test "returns list of lead employees", %{leads: leads} do
      [
        %{id: bob_id, first_name: bob_name},
        %{id: helen_id, first_name: helen_name}
      ] = leads

      [
        # from seed
        %{first_name: "Bill", last_name: "Billov"},
        %{id: ^bob_id, first_name: ^bob_name},
        %{id: ^helen_id, first_name: ^helen_name},
        # from seed
        %{first_name: "Kate", last_name: "Kotovich"}
      ] = Teams.list_lead_employees() |> Enum.sort()
    end

    test "returns list of lead employees for select", %{leads: leads} do
      [%{id: bob_id}, %{id: helen_id}] = leads

      assert [
               # from seed
               [key: "Bill Billov", value: 2675],
               [key: "Bob B", value: bob_id],
               [key: "Helen H", value: helen_id],
               # from seed
               [key: "Kate Kotovich", value: 2677]
             ] == Teams.list_lead_employees_for_select()
    end

    test "returns list of lead employees with selected", %{leads: leads} do
      [%{id: bob_id}, %{id: helen_id}] = leads

      [
        [selected: false, key: "Bill Billov", value: _],
        [selected: false, key: "Bob B", value: ^bob_id],
        [selected: false, key: "Helen H", value: ^helen_id],
        [selected: false, key: "Kate Kotovich", value: _]
      ] = Teams.list_lead_employees_for_select(nil)

      [
        [selected: false, key: "Bill Billov", value: _],
        [selected: true, key: "Bob B", value: ^bob_id],
        [selected: false, key: "Helen H", value: ^helen_id],
        [selected: false, key: "Kate Kotovich", value: _]
      ] = Teams.list_lead_employees_for_select(bob_id)

      [
        [selected: false, key: "Bill Billov", value: _],
        [selected: false, key: "Bob B", value: ^bob_id],
        [selected: true, key: "Helen H", value: ^helen_id],
        [selected: false, key: "Kate Kotovich", value: _]
      ] = Teams.list_lead_employees_for_select(helen_id)
    end
  end

  describe "filter employees" do
    @describetag :filter_employees

    setup do
      lead_role = Repo.get_by(Role, name: "Lead")
      role_1 = Repo.get_by(Role, name: "DevOps")
      role_2 = Repo.get_by(Role, name: "BA")

      team_1 = team_fixture(%{"name" => "Team 1"})
      team_2 = team_fixture(%{"name" => "Team 2"})
      team_3 = team_fixture(%{"name" => "Team 3"})

      bob =
        employee_fixture(%{
          "first_name" => "Bob",
          "last_name" => "B",
          "role_ids" => [lead_role.id, role_1.id],
          "team_id" => team_1.id
        })

      bill =
        employee_fixture(%{
          "first_name" => "Bill",
          "last_name" => "B",
          "role_ids" => [role_1.id, role_2.id],
          "team_id" => team_1.id
        })

      helen =
        employee_fixture(%{
          "first_name" => "Helen",
          "last_name" => "H",
          "role_ids" => [lead_role.id, role_1.id, role_2.id],
          "team_id" => team_2.id
        })

      kate =
        employee_fixture(%{
          "first_name" => "Kate",
          "last_name" => "K",
          "role_ids" => [role_1.id],
          "team_id" => team_2.id
        })

      %{
        employees: [bob, bill, helen, kate],
        teams: [team_1, team_2, team_3],
        roles: [lead_role, role_1, role_2]
      }
    end

    test "returns list of employees by team_id", state do
      %{
        employees: [bill, bob, helen, kate],
        teams: [team_1, team_2, team_3]
      } = state

      assert Teams.list_employees_by_team(team_1.id, [:roles])
             |> Enum.sort() == [bill, bob] |> Enum.sort()

      assert Teams.list_employees_by_team(team_2.id, [:roles])
             |> Enum.sort() == [helen, kate] |> Enum.sort()

      assert Teams.list_employees_by_team(team_3.id, [:roles]) == []
    end

    test "splits list of employees by role", state do
      %{employees: [bob, bill, helen, kate] = employees} = state

      assert Teams.split_employees_by_role(employees, "Lead") ==
               {[bob, helen], [bill, kate]}

      assert Teams.split_employees_by_role(employees, "BA") ==
               {[bill, helen], [bob, kate]}

      assert Teams.split_employees_by_role(employees, "DevOps") ==
               {[bob, bill, helen, kate], []}
    end

    test "filters employees by role_id", state do
      %{
        employees: [
          %{id: bob_id},
          %{id: bill_id},
          %{id: helen_id},
          %{id: kate_id}
        ],
        roles: [lead_role, role_1, role_2]
      } = state

      ids =
        Teams.list_employees_by_role_id(lead_role.id, [:roles])
        |> Enum.map(& &1.id)

      assert bob_id in ids
      refute bill_id in ids
      assert helen_id in ids
      refute kate_id in ids

      ids =
        Teams.list_employees_by_role_id(role_1.id, [:roles])
        |> Enum.map(& &1.id)

      assert bob_id in ids
      assert bill_id in ids
      assert helen_id in ids
      assert kate_id in ids

      ids =
        Teams.list_employees_by_role_id(role_2.id, [:roles])
        |> Enum.map(& &1.id)

      refute bob_id in ids
      assert bill_id in ids
      assert helen_id in ids
      refute kate_id in ids
    end
  end
end
