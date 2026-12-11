defmodule BeTeam.Repo.Migrations.AddEmployeeDateOfBirth do
  use Ecto.Migration

  def change do
    alter table(:employees) do
      add :date_of_birth, :date
    end
  end
end
