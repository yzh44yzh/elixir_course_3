defmodule BeTeamWeb.TeamController do
  use BeTeamWeb, :controller

  alias BeTeam.Teams
  alias BeTeam.Teams.Team

  require Logger

  def index(conn, _params) do
    teams = Teams.list_teams([:team_lead])
    render(conn, :index, teams: teams, page_title: "Teams")
  end

  def new(conn, _params) do
    changeset = Teams.change_team(%Team{})
    render(conn, :new, changeset: changeset, page_title: "Teams . New")
  end

  def create(conn, %{"team" => team_params}) do
    case Teams.create_team(team_params) do
      {:ok, team} ->
        conn
        |> put_flash(:info, "Team created successfully.")
        |> redirect(to: ~p"/teams/#{team}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset, page_title: "Teams . New")
    end
  end

  def show(conn, %{"id" => id}) do
    team = Teams.get_team!(id, [:team_lead])

    team_lead_id = if team.team_lead, do: team.team_lead.id, else: nil

    team_members =
      Teams.list_employees_by_team(team.id, [:lead])
      |> Enum.filter(fn employee -> employee.id != team_lead_id end)

    render(conn, :show,
      team: team,
      team_members: team_members,
      page_title: "Teams . " <> team.name
    )
  end

  def edit(conn, %{"id" => id}) do
    team = Teams.get_team!(id)
    changeset = Teams.change_team(team)
    render(conn, :edit, team: team, changeset: changeset, page_title: "Teams . Edit")
  end

  def update(conn, %{"id" => id, "team" => team_params}) do
    team = Teams.get_team!(id)

    case Teams.update_team(team, team_params) do
      {:ok, team} ->
        conn
        |> put_flash(:info, "Team updated successfully.")
        |> redirect(to: ~p"/teams/#{team}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, team: team, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    team = Teams.get_team!(id)
    {:ok, _team} = Teams.delete_team(team)

    conn
    |> put_flash(:info, "Team deleted successfully.")
    |> redirect(to: ~p"/teams")
  end
end
