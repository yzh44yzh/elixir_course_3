defmodule BeTeam.Repo.Migrations.AddEmployeePersonalId do
  use Ecto.Migration

  def change do
    alter table(:employees) do
      add :personal_id, :string
    end

    create unique_index(:employees, [:personal_id])
  end
end
