# Lesson 01

- [X] project
  - [X] generate project without channels and mailer
  - [X] review files
  - [X] setup config for DB dev/test
  - [X] build and run
  - [X] check db connection dev/test

```
mix help phx.new
mix phx.new --no-live --no-mailer be_team
-- DB config
mix phx.server
http://localhost:4000

iex -S mix phx.server
Application.get_env(:be_team, BeTeam.Repo)
h Ecto.Adapters.SQL.query
Ecto.Adapters.SQL.query(BeTeam.Repo, "select 1")

MIX_ENV=test iex -S mix phx.server
Application.get_env(:be_team, BeTeam.Repo)
Ecto.Adapters.SQL.query(BeTeam.Repo, "select 1")

alias phx='iex -S mix phx.server'
.iex.exs
alias BeTeam.Repo
```

- [X] Team
  - [X] generate html
  - [X] review files
  - [X] date as UTC with timezone
  - [X] add routing and run migration
  - [X] check UI

```
mix phx.gen

mix help phx.gen.html

mix phx.gen.html context schema resouce fields-list

mix phx.gen.html Teams Team teams \
name:string \
type:string \
description:string

mix phx.gen.html
mix phx.gen.json     # no html templates
mix phx.gen.context  # no web (controller, view)
mix phx.gen.schema   # no context

Migration:
timestamps(type: :utc_datetime_usec)
mix ecto.migrate

mix phx.routes
http://localhost:4000/teams

psql beteam_dev beteam

BeTeam.Teams.list_teams
Repo.get(BeTeam.Teams.Team, 1)

.iex.exs
alias BeTeam.Teams
alias BeTeam.Teams.Team
```


- [X] Employee
  - [X] generate html
  - [X] review files
  - [X] relation to team
  - [X] run migration
  - [X] check UI
  - [X] preload Employees for Team

```
mix phx.gen.html Teams Employee employees \
first_name:string \
sur_name:string \
last_name:string \
role:string \
description:string

Employee:
  belongs_to :team, BeTeam.Teams.Team
Team:
  has_many :employees, BeTeam.Teams.Employee
Migration:
  add :team_id, references(:teams, on_delete: :nothing)
  timestamps(type: :utc_datetime_usec)

mix ecto.migrate

mix phx.routes
http://localhost:4000/employees

psql beteam_dev beteam
update employees set team_id = 1;

BeTeam.Teams.list_employees

BeTeam.Repo.all(BeTeam.Teams.Team)
BeTeam.Repo.all(BeTeam.Teams.Team) |> BeTeam.Repo.preload(:employees)

import Ecto.Query, only: [from: 2, where: 2, preload: 2]

BeTeam.Repo.all(
  from t in BeTeam.Teams.Team,
  where: t.type == "Dev",
  preload: [:employees]
)
```

- [-] bind Employee to Team in UI
  - [X] link to show employee
  - [X] show employee -- show team name
  - [X] show list -- show team name
  - [ ] create form -- select {team.id, team.name}
  - [ ] update form -- select {team.id, team.name}

```
employee_html/index.html.heex
  <:action :let={employee}>
    <.link navigate={~p"/employees/#{employee}"}>Show</.link>
  </:action>
  <:action :let={employee}>
    <.link navigate={~p"/employees/#{employee}/edit"}>Edit</.link>
  </:action>

defmodule BeTeamWeb.EmployeeHTML do
  def employee_form(assigns)

  def team_name(team_id) do
    team = Teams.get_team!(team_id)
    team.name
  end

employee_html/show.html.heex
  <:item title="Team"><%= team_name(@employee.team_id) %></:item>

employee_html/index.html.heex
  <:col :let={employee} label="Team"><%= team_name(employee.team_id) %></:col>
```

## Нюансы

Start your Phoenix app with:
`mix phx.server`
так не годится, надо так:
`iex -S mix phx.server`

Phoenix assumes that our PostgreSQL database will have a postgres user account
with the correct permissions and a password of "postgres".
If that isn't the case, please see the Mix Tasks Guide to learn more about
the mix ecto.create task.

ecto migrations -- нет защиты от модификации миграций.

Note that when you first create your Phoenix app using mix phx.new
it is possible to specify options that will affect the presence
and layout of the assets directory.
посмотреть, какие настройки там есть.

Создал юзера beteam и две базы beteam_dev, beteam_test
пароль bt1234

css сразу не сгеренировался, запустил вручную
mix assets.deploy

вероятно из-за того, что не работал inotify
установил и inotify-tools тоже