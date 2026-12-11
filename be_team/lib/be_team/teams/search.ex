defmodule BeTeam.Teams.Search do
  require Logger

  import Ecto.Query, warn: false

  alias BeTeam.Repo
  alias BeTeam.Teams.Employee
  alias BeTeam.Teams.SearchEmployee

  def empty_changeset do
    SearchEmployee.empty_changeset(%SearchEmployee{})
  end

  @spec search(map()) :: {:ok, [Employee.t()]} | {:error, Ecto.Changeset.t()}
  def search(attrs) do
    %SearchEmployee{}
    |> SearchEmployee.changeset(attrs)
    |> do_search()
  end

  def do_search(%Ecto.Changeset{valid?: false} = cs), do: {:error, cs}

  def do_search(%Ecto.Changeset{valid?: true, changes: changes}) do
    query =
      base_query()
      |> search_by_name(changes[:name])
      |> search_by_personal_id(changes[:personal_id])
      |> search_by_description(changes[:description])
      |> search_by_team(changes[:team_ids])
      |> search_by_role(changes[:role_ids])
      |> search_by_date_of_birth_from(changes[:date_of_birth_from])
      |> search_by_date_of_birth_to(changes[:date_of_birth_to])

    {:ok, Repo.all(query)}
  end

  def base_query do
    from e in Employee,
      join: er in "employees_to_roles",
      on: e.id == er.employee_id,
      group_by: e.id
  end

  def search_by_name(query, nil), do: query

  def search_by_name(query, names) do
    name_patterns =
      String.split(names, " ", trim: true)
      |> Enum.map(fn name -> "%" <> name <> "%" end)

    name_pattern_conditions(query, name_patterns)
  end

  def name_pattern_conditions(query, nil), do: query

  def name_pattern_conditions(query, []), do: query

  def name_pattern_conditions(query, name_patterns) do
    [first_pattern | rest_patterns] = name_patterns

    query =
      from [e, _] in query,
        where: ilike(e.first_name, ^first_pattern),
        or_where: ilike(e.last_name, ^first_pattern),
        or_where: ilike(e.surname, ^first_pattern)

    Enum.reduce(
      rest_patterns,
      query,
      fn name_pattern, curr_query ->
        from [e, er] in curr_query,
          or_where: ilike(e.first_name, ^name_pattern),
          or_where: ilike(e.last_name, ^name_pattern),
          or_where: ilike(e.surname, ^name_pattern)
      end
    )
  end

  def search_by_personal_id(query, nil), do: query

  def search_by_personal_id(query, personal_id) do
    pattern = "%" <> personal_id <> "%"
    from [e, _] in query, where: ilike(e.personal_id, ^pattern)
  end

  def search_by_description(query, nil), do: query

  def search_by_description(query, description) do
    pattern = "%" <> description <> "%"
    from [e, _] in query, where: ilike(e.description, ^pattern)
  end

  def search_by_team(query, nil), do: query

  def search_by_team(query, []), do: query

  def search_by_team(query, team_ids) do
    from [e, er] in query,
      where: e.team_id in ^team_ids
  end

  def search_by_role(query, nil), do: query

  def search_by_role(query, []), do: query

  def search_by_role(query, role_ids) do
    from [e, er] in query,
      where: er.role_id in ^role_ids
  end

  def search_by_date_of_birth_from(query, nil), do: query

  def search_by_date_of_birth_from(query, date) do
    from [e, _] in query,
      where: e.date_of_birth >= ^date
  end

  def search_by_date_of_birth_to(query, nil), do: query

  def search_by_date_of_birth_to(query, date) do
    from [e, _] in query,
      where: e.date_of_birth <= ^date
  end
end
