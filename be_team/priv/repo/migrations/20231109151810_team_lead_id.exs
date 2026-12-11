defmodule BeTeam.Repo.Migrations.TeamLeadId do
  use Ecto.Migration

  def change do
    alter table(:teams) do
      add :lead_id, references(:employees, on_delete: :nothing)
    end
  end
end
