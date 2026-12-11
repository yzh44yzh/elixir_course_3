defmodule BeTeam.Repo.Migrations.RenameTeamleadToLead do
  use Ecto.Migration

  def change do
    rename table(:employees), :team_lead_id, to: :lead_id
  end
end
