defmodule BeTeam.Repo.Migrations.AddFieldsToRequest do
  use Ecto.Migration

  def change do
    alter table(:requests) do
      add :from_date, :date
      add :num_days, :integer
    end
  end
end
