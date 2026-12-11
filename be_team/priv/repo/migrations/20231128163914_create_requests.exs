defmodule BeTeam.Repo.Migrations.CreateRequests do
  use Ecto.Migration

  def change do
    create table(:requests) do
      add :sender, :integer
      add :receiver, :integer
      add :type, :string
      add :status, :string
      add :message, :string

      timestamps()
    end
  end
end
