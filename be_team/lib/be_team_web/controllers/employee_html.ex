defmodule BeTeamWeb.EmployeeHTML do
  use BeTeamWeb, :html

  alias BeTeam.Teams
  alias BeTeam.Teams.Employee
  alias BeTeam.Zodiac.Zodiac

  embed_templates "employee_html/*"

  @doc """
  Renders a employee form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def employee_form(assigns)

  attr :changeset, Ecto.Changeset, default: nil
  attr :action, :string, required: true

  def search_form(assigns)

  attr :employees, :list
  attr :show_team_info, :boolean, default: true

  def employee_list(assigns)

  attr :team_id, :integer, required: true

  def show_team(assigns) do
    team = Teams.get_team!(assigns.team_id)
    team_type = Teams.get_team_type!(team.type_id)
    assigns = assign(assigns, :team_name, team.name)
    assigns = assign(assigns, :team_type, team_type.name)

    ~H"""
    <b><%= @team_name %></b> / <%= @team_type %>
    """
  end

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

  attr :date, :any, required: true
  attr :detailed, :boolean, default: false

  def show_zodiac(assigns) do
    sign = Zodiac.get_sign(assigns.date)
    assigns = assign(assigns, :sign_symbol, sign.symbol)
    assigns = assign(assigns, :sign_name, sign.name)

    if assigns.detailed do
      ~H"<%= @sign_symbol %> <%= @sign_name %>"
    else
      ~H"<%= @sign_symbol %>"
    end
  end

  attr :employee, :map, required: true

  def employee_name(assigns) do
    case assigns.employee do
      %Employee{} ->
        ~H"""
        <%= @employee.first_name %> <%= @employee.last_name %>
        """

      _ ->
        ~H"Unknown"
    end
  end
end
