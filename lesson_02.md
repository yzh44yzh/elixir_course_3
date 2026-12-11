# Lesson 02

## Function Components

- Function components can be defined as functions
- that receive assigns as argument
- and call the H sigil.

- Function components can declare which attributes are expected,
- which are validated at compilation time.

```
defmodule BeTeamWeb.EmployeeHTML do
...
  attr :team_id, :integer

  def team_name(assigns) do
    team = Teams.get_team!(assigns.team_id)
    assigns = assign(assigns, :team_name, team.name)
    assigns = assign(assigns, :team_type, team.type)
    ~H"""
    <b><%= @team_name %></b> / <%= @team_type %>
    """
  end

employee_html/index.html.heex
  <:col :let={employee} label="Team"><.team_name team_id={employee.team_id}/></:col>

employee_html/show.html.heex
  <:item title="Team"><.team_name team_id={@employee.team_id}/></:item>

```

## Teams Selector

First step, show teams.

```
defmodule BeTeamWeb.TeamHTML do
  ...
  attr :selected_team_id, :integer, default: nil

  def teams_selector(assigns) do
    teams = Teams.list_teams()
    assigns = assign(assigns, :teams, teams)
    ~H"""
    <p :for={team <- @teams}><%= team.id %> / <%= team.name %></p>
    """
  end

employee_html/new.html.heex
  <BeTeamWeb.TeamHTML.teams_selector />
```

Second step, make selector.

```
defmodule BeTeamWeb.TeamHTML do
  ...
  def teams_selector(assigns) do
    teams = Teams.list_teams()
    assigns = assign(assigns, :teams, teams)
    ~H"""
    <select name="employee[team_id]">
      <%= for team <- @teams do %>
      <option value={team.id} selected={team.id == @selected_team_id}>
        <%= team.name %>
      </option>
      <% end %>
    </select>
    """
  end

employee_html/employee_form.html.heex
  <.input field={f[:description]} type="text" label="Description" />
  <BeTeamWeb.TeamHTML.teams_selector selected_team_id={@changeset.data.team_id} />
  <:actions>
    <.button>Save Employee</.button>
  </:actions>
```

Third step, submit form

```
defmodule BeTeam.Teams.Employee do
  ...
  def changeset(employee, attrs) do
    employee
    |> cast(attrs, [:first_name, :surname, :last_name, :role, :description, :team_id])
    |> validate_required([:first_name, :surname, :last_name, :role, :description, :team_id])
```
