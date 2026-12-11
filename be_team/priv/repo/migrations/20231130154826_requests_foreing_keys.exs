defmodule BeTeam.Repo.Migrations.RequestsForeingKeys do
  use Ecto.Migration

  def change do
    alter table(:requests) do
      remove :sender
      remove :receiver
      add :sender_id, references(:employees, on_delete: :nothing)
      add :receiver_id, references(:employees, on_delete: :nothing)
    end
  end
end
