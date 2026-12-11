# Lesson 03

## Team Type

Show TeamType.name instead of id in team index and show.

```
defmodule BeTeam.Teams do
  def get_team_type!(id), do: Repo.get!(TeamType, id)

defmodule BeTeamWeb.TeamHTML do
  def team_type(assigns) do
    type = Teams.get_team_type!(assigns.type_id)
    assigns = assign(assigns, :type_name, type.name)
    ~H"<%= @type_name %>"
  end

team_html/index.html.heex
  <:col :let={team} label="Type"><.team_type type_id={team.type_id} /></:col>

team_html/show.html.heex
  <:item title="Type"><.team_type type_id={@team.type_id} /></:item>

defmodule BeTeamWeb.EmployeeHTML do
  def show_team(assigns) do
    team = Teams.get_team!(assigns.team_id)
    type = Teams.get_team_type!(team.type_id)
    assigns = assign(assigns, :team_name, team.name)
    assigns = assign(assigns, :team_type, type.name)
    ~H"""
    <b><%= @team_name %></b> / <%= @team_type %>
    """
  end
```

## Roles, schema and migration

Generate schema and migration

```
mix phx.gen.schema Teams.Role roles name:string:unique
```

Schema and migration is ok, nothing to fix.

Seed Roles

```
alias BeTeam.Teams.Role

~w"Lead Dev QA DevOps Support"
|> Enum.each(fn name ->
  args = %{name: name}
  Role.changeset(%Role{}, args) |> Repo.insert(on_conflict: :nothing)
end)

mix run priv/repo/seeds.exs
```

## Roles, many-to-many

Many-to-many Role/Employee

```
mix ecto.gen.migration create_employee_to_roles

defmodule BeTeam.Repo.Migrations.CreateEmployeeToRoles do
  use Ecto.Migration

  def change do
    create table(:employee_to_roles, primary_key: false) do
      add :employee_id, references(:employees, on_delete: :nothing)
      add :role_id, references(:roles, on_delete: :nothing)
    end

    create index(:employee_to_roles, [:employee_id])
    create unique_index(:employee_to_roles, [:employee_id, :role_id])
  end
end

insert into employee_to_roles values(1, 2);
Teams.get_employee!(1) |> Repo.preload([:roles])

insert into employee_to_roles values(1, 1);
Teams.get_employee!(1) |> Repo.preload([:roles])
```

## Roles, employee form

Roles selector in new/edit form

```
defmodule BeTeam.Teams.Employee do
  remove :role field, also from changeset
  many_to_many :roles, Role, join_through: "employee_to_roles", on_replace: :delete

defmodule BeTeam.Teams do
  def list_roles_for_select(%Employee{} = employee) do
    employee = Repo.preload(employee, :roles)
    selected_role_ids = Enum.map(employee.roles, fn role -> role.id end)

    Repo.all(Role)
    |> Enum.map(fn role->
      [key: role.name, value: role.id, selected: role.id in selected_role_ids]
    end)
  end

employee_form
  <.input field={f[:role_ids]}
    type="select"
    label="Roles"
    multiple={true}
    options={BeTeam.Teams.list_roles_for_select(@changeset.data)}
  />

index/show
  <:col :let={employee} label="Roles">TODO</:col>
```

## Roles, submit employee form

```
defmodule BeTeam.Teams do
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
  def change_employee(%Employee{} = employee) do
    change_employee(employee, %{})
  end

  def change_employee(%Employee{} = employee, %{"role_ids" => role_ids} = attrs) do
    roles = list_roles_by_ids(role_ids)

    employee
    |> Repo.preload(:roles)
    |> Employee.changeset(attrs)
    |> Ecto.Changeset.put_assoc(:roles, roles)
  end
  def list_roles_by_ids(role_ids) do
    Repo.all(from r in Role, where: r.id in ^role_ids)
  end
```

## Roles, show them for employee

```
Teams:
  def list_roles_for_employee(%Employee{} = employee) do
    employee = Repo.preload(employee, [:roles])
    employee.roles
  end

employee_html
  attr :employee, :map, required: true

  def show_roles(assigns) do
    roles = Teams.list_roles_for_employee(assigns.employee)
    assigns = assign(assigns, :roles, roles)

    ~H"""
    <%= for role <- @roles do %>
    <ul>
      <li><%= role.name %></li>
    </ul>
    <% end %>
    """
  end

index
  <:col :let={employee} label="Roles"><.show_roles employee={employee} /></:col>

show
  <:item title="Roles"><.show_roles employee={@employee} /></:item>
```