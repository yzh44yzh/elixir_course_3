defmodule BeTeam.Teams do
  @moduledoc """
  The Teams context.
  """

  import Ecto.Query, only: [from: 2, where: 3]

  alias BeTeam.Repo

  alias BeTeam.Teams.Team
  alias BeTeam.Teams.TeamType
  alias BeTeam.Teams.Role

  @doc """
  Returns the list of teams.

  ## Examples

      iex> list_teams()
      [%Team{}, ...]

  """
  def list_teams(), do: list_teams([])

  def list_teams([]), do: Repo.all(Team)

  def list_teams(list), do: Repo.all(Team) |> Repo.preload(list)

  def list_teams_for_select() do
    list_teams()
    |> Enum.map(fn team -> [key: team.name, value: team.id] end)
  end

  @doc """
  Gets a single team.

  Raises `Ecto.NoResultsError` if the Team does not exist.

  ## Examples

      iex> get_team!(123)
      %Team{}

      iex> get_team!(456)
      ** (Ecto.NoResultsError)

  """
  def get_team!(id), do: get_team!(id, [])

  def get_team!(id, []), do: Repo.get!(Team, id)

  def get_team!(id, list), do: Repo.get!(Team, id) |> Repo.preload(list)

  @doc """
  Creates a team.

  ## Examples

      iex> create_team(%{field: value})
      {:ok, %Team{}}

      iex> create_team(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_team(attrs \\ %{}) do
    %Team{}
    |> Team.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a team.

  ## Examples

      iex> update_team(team, %{field: new_value})
      {:ok, %Team{}}

      iex> update_team(team, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_team(%Team{} = team, attrs) do
    team
    |> Team.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a team.

  ## Examples

      iex> delete_team(team)
      {:ok, %Team{}}

      iex> delete_team(team)
      {:error, %Ecto.Changeset{}}

  """
  def delete_team(%Team{} = team) do
    Repo.delete(team)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking team changes.

  ## Examples

      iex> change_team(team)
      %Ecto.Changeset{data: %Team{}}

  """
  def change_team(%Team{} = team, attrs \\ %{}) do
    Team.changeset(team, attrs)
  end

  alias BeTeam.Teams.Employee

  @doc """
  Returns the list of employees.

  ## Examples

      iex> list_employees()
      [%Employee{}, ...]

  """
  def list_employees(), do: list_employees([])

  def list_employees([]), do: Repo.all(Employee)

  def list_employees(list), do: Repo.all(Employee) |> Repo.preload(list)

  def list_employees_by_team(team_id) do
    list_employees_by_team(team_id, [])
  end

  def list_employees_by_team(team_id, preload) do
    Employee
    |> where([e], e.team_id == ^team_id)
    |> Repo.all()
    |> Repo.preload(preload)
  end

  def list_employees_by_role_id(role_id) do
    list_employees_by_role_id(role_id, [])
  end

  def list_employees_by_role_id(role_id, preload) do
    query =
      from e in Employee,
        join: er in "employees_to_roles",
        on: e.id == er.employee_id,
        join: r in Role,
        on: r.id == er.role_id,
        where: r.id == ^role_id

    Repo.all(query) |> Repo.preload(preload)
  end

  @doc """
  Gets a single employee.

  Raises `Ecto.NoResultsError` if the Employee does not exist.

  ## Examples

      iex> get_employee!(123)
      %Employee{}

      iex> get_employee!(456)
      ** (Ecto.NoResultsError)

  """
  def get_employee!(id), do: get_employee!(id, [])

  def get_employee!(id, []), do: Repo.get!(Employee, id)

  def get_employee!(id, list), do: Repo.get!(Employee, id) |> Repo.preload(list)

  @spec get_employee(pos_integer()) :: {:ok, Employee.t()} | :not_found
  def get_employee(id) do
    case Repo.get(Employee, id) do
      nil -> :not_found
      %Employee{} = empl -> {:ok, empl}
    end
  end

  @doc """
  Creates a employee.

  ## Examples

      iex> create_employee(%{field: value})
      {:ok, %Employee{}}

      iex> create_employee(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_employee(attrs \\ %{}) do
    %Employee{}
    |> change_employee(attrs)
    |> Repo.insert()
  end

  def update_employee(%Employee{} = employee, attrs) do
    employee
    |> change_employee(attrs)
    |> Repo.update()
  end

  def delete_employee(%Employee{} = employee) do
    Ecto.Adapters.SQL.query(
      Repo,
      "delete from employees_to_roles where employee_id = $1",
      [employee.id]
    )

    Repo.delete(employee)
  end

  def change_employee(%Employee{} = employee, attrs \\ %{}) do
    roles = get_roles(attrs["role_ids"])
    attrs = Map.put(attrs, "roles", roles)

    employee
    |> Repo.preload([:roles])
    |> Employee.changeset(attrs)
    |> Ecto.Changeset.put_assoc(:roles, roles)
  end

  def list_team_types do
    Repo.all(TeamType)
  end

  def list_team_types_for_select do
    list_team_types()
    |> Enum.reduce([], fn ttype, acc -> [{ttype.name, ttype.id} | acc] end)
  end

  def get_team_type!(type_id) do
    Repo.get!(TeamType, type_id)
  end

  def get_roles(nil), do: []

  def get_roles(role_ids) do
    Repo.all(
      from r in Role,
        where: r.id in ^role_ids
    )
  end

  def list_roles_for_employee(employee_id) when is_integer(employee_id) do
    employee_id
    |> get_employee!()
    |> list_roles_for_employee()
  end

  def list_roles_for_employee(%Employee{} = employee) do
    employee = Repo.preload(employee, [:roles])
    employee.roles
  end

  @spec split_employees_by_role([Employee.t()], String.t()) ::
          {[Employee.t()], [Employee.t()]}
  def split_employees_by_role(employees, role_name) do
    employees
    |> Repo.preload([:roles])
    |> Enum.reduce(
      {[], []},
      fn employee, {with_role, without_role} ->
        role_names = Enum.map(employee.roles, & &1.name)

        if role_name in role_names do
          {[employee | with_role], without_role}
        else
          {with_role, [employee | without_role]}
        end
      end
    )
    |> then(fn {lst1, lst2} -> {Enum.reverse(lst1), Enum.reverse(lst2)} end)
  end

  def list_roles_for_select() do
    Repo.all(Role)
    |> Enum.map(fn role -> [key: role.name, value: role.id] end)
  end

  def list_roles_for_select(employee_or_id) do
    selected_role_ids =
      list_roles_for_employee(employee_or_id)
      |> Enum.map(fn role -> role.id end)

    list_roles_for_select()
    |> Enum.map(fn option ->
      new_key = {:selected, option[:value] in selected_role_ids}
      [new_key | option]
    end)
  end

  def list_lead_employees() do
    query =
      from e in Employee,
        join: er in "employees_to_roles",
        on: e.id == er.employee_id,
        join: r in Role,
        on: r.id == er.role_id,
        where: r.name == "Lead"

    Repo.all(query)
  end

  def list_lead_employees_for_select() do
    list_lead_employees()
    |> Enum.map(fn employee ->
      key = employee.first_name <> " " <> employee.last_name
      [key: key, value: employee.id]
    end)
    |> Enum.sort()
  end

  def list_lead_employees_for_select(employee_id) do
    list_lead_employees_for_select()
    |> Enum.map(fn option ->
      new_key = {:selected, option[:value] == employee_id}
      [new_key | option]
    end)
  end

  def list_roles() do
    Repo.all(Role)
  end
end
