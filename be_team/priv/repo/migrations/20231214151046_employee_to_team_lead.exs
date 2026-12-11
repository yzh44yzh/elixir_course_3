defmodule BeTeam.Repo.Migrations.EmployeeToTeamLead do
  use Ecto.Migration

  def change do
    alter table(:employees) do
      add :team_lead_id, references(:employees, on_delete: :nothing)
    end
  end
end
