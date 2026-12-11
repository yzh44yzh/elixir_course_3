defmodule BeTeam.Repo.Migrations.RenameEmplConstraint do
  use Ecto.Migration

  def change do
    execute(&execute_up/0, &execute_down/0)
  end

  def execute_up do
    query = """
    ALTER TABLE employees
    RENAME CONSTRAINT employees_team_lead_id_fkey
    TO employees_lead_id_fkey
    """

    repo().query!(query)
  end

  def execute_down do
  end
end
