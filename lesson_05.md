# Lesson 05

### Seed test db with types and roles

```
mix.exs
test: ["ecto.create --quiet", "ecto.migrate --quiet", "run priv/repo/seeds.exs", "test"],
```

Team fixtures:
- string keys instead of atoms
- employee: date_of_birth, role_ids, personal_id
- employee: create team, add team_id

```
  def team_fixture(attrs \\ %{}) do
    {:ok, team} =
      attrs
      |> Enum.into(%{
        "name" => "some name",
        "type_id" => "1",
        "description" => "some description"
      })
      |> BeTeam.Teams.create_team()

    team
  end

  def employee_fixture(attrs \\ %{}) do
    team = team_fixture()

    {:ok, employee} =
      attrs
      |> Enum.into(%{
        "first_name" => "some first_name",
        "surname" => "some surname",
        "last_name" => "some last_name",
        "date_of_birth" => ~D[2000-10-10],
        "role_ids" => [1],
        "team_id" => team.id,
        "personal_id" => Ecto.UUID.generate(),
        "description" => "some description"
      })
      |> BeTeam.Teams.create_employee()

    employee
  end
```

### Teams.list_employees, get_employee -- preload roles

```
  def list_employees(preload_roles \\ false)
  def list_employees(true), do: Repo.all(Employee) |> Repo.preload([:roles])
  def list_employees(false), do: Repo.all(Employee)

  def get_employee!(id, preload_roles \\ false)
  def get_employee!(id, true), do: Repo.get!(Employee, id) |> Repo.preload([:roles])
  def get_employee!(id, false), do: Repo.get!(Employee, id)
```

Now fix all tests in team_tests

- string keys instead of atoms
- employee: date\_of\_birth, role\_ids, personal\_id
- employee: create team, add team\_id
- preload roles

### test/be_team_web

Check them:
- page_controller_test.exs
- error_html_test.exs
- error_json_test.exs

team_controller_test.exs fix attributes
- string keys instead of atoms
- type_id instead of types

```
  @create_attrs %{
     "description" => "some description",
     "name" => "some name",
     "type_id" => "1"
   }

  @update_attrs %{
     "description" => "some updated description",
     "name" => "some updated name",
     "type_id" => "2"
   }

  @invalid_attrs %{
     "description" => nil,
     "name" => nil,
     "type_id" => nil
   }
```

employee_controller_test.exs fix attributes
- string keys instead of atoms
- employee: date_of_birth, role_ids, personal_id
- employee: create team, add team_id

```
  @create_attrs %{
     "first_name" => "some first_name",
     "surname" => "some surname",
     "last_name" => "some last_name",
     "date_of_birth" => ~D[2000-10-10],
     "role_ids" => [1],
     "personal_id" => Ecto.UUID.generate(),
     "description" => "some description"
   }

  @update_attrs %{
     "first_name" => "some updated first_name",
     "surname" => "some updated surname",
     "last_name" => "some updated last_name",
     "date_of_birth" => ~D[2000-10-11],
     "role_ids" => [1, 2],
     "description" => "some updated description"
   }

  @invalid_attrs %{
     "first_name" => nil,
     "surname" => nil,
     "last_name" => nil
   }

  describe "create employee" do
    test "redirects to show when data is valid", %{conn: conn} do
      team = team_fixture()
      attrs = Map.merge(@create_attrs, %{"team_id" => team.id})
      conn = post(conn, ~p"/employees", employee: attrs)
```

When all tests are passed push changes and allow others to pull them.


### Navigation

components/layouts/app.html.heex
```
<main class="px-4 py-20 sm:px-6 lg:px-8">
  <div class="mx-auto max-w-2xl">
    <.flash_group flash={@flash} />
    <div style="margin-bottom: 2em">
      <.link href={~p"/"}>Home</.link> |
      <.link href={~p"/teams"}>Teams</.link> |
      <.link href={~p"/employees"}>Employees</.link>
    </div>
    <%= @inner_content %>
  </div>
</main>
```

controllers/page_html/home.html.heex
```
<.header>
  BeTeam
</.header>
<p>Welcome to BeTeam!</p>
```

### Page Title

components/layouts/root.html.heex
```
<.live_title>
  BeTeam . <%= assigns[:page_title] %>
  </.live_title>

employee_controller, page_controller, team_controller
  add page_title to each render
  render(conn, :edit, employee: employee, changeset: changeset, page_title: "Employees")
```
