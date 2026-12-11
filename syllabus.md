# Уроки

## Lesson 01
10.10.2023


## Lesson 02
12.10.2023

- [X] function component
- [X] team selector
- [X] use team selector in new/edit forms
- [X] submit new form -- save with team_id
- [X] edit form, selected team

- [X] Team Types
  - [X] type schema & migration
  - [X] seed, idempotency
  - [X] connect team to types, schema & migration
  - [X] show team
  - [X] new team form
  - [X] edit team form


## Lesson 03
17.10.2023

- [X] Team Types
  - [X] show type.name instead of id
  - [X] fix BeTeamWeb.EmployeeHTML.show_team,
    no more team.type but team.type_id

- [X] Roles
  - [X] Generate schema and migration
  - [X] Seed
  - [X] read doc about many to many relation
    https://hexdocs.pm/phoenix/contexts.html#in-context-relationships
  - [X] many-to-many table
  - [X] Bind Roles to Employee
  - [X] fill table employee_to_roles, check preload
  - [X] Roles selector in new/edit form
  - [X] Employee changeset, accept roles
  - [X] show selected roles in selector
  - [X] Employee show roles index/show


## Lesson 04

19.10.2023

- [X] валидация role_ids
  - [X] validator
  - [X] reproduce
  - [X] highlight invalid Role

- [X] Employee
  - [X] optional description
  - [X] add uniq personal ID (из паспорта)
  - [X] handle not uniq personal ID

- [X] Employee
  - [X] date of birth
    input type="date"

- [X] знак гороскопа
  - [X] get_sign


## Lesson 05

24.10.2023

- [X] fix existing tests
  - [X] teams_test -- fixed
  - [X] page_controller_test.exs -- nothing to fix
  - [X] error_html_test.exs -- nothing to fix
  - [X] error_json_test.exs -- nothing to fix
  - [X] team_controller_test.exs
  - [X] employee_controller_test.exs

- [X] знак гороскопа
  - [X] unit tests
  - [X] fix bugs
  - [X] show


## Lesson 06

2023-10-26

- [X] layout
  - [X] navigation: teams, employees
  - [X] page title

- [X] поиск сотрудников по фильтру
  - [X] route, controller, view
  - [X] form, submit
  - [X] search module
  - [X] make query


## Lesson 07

2023-10-31

- [X] непонятное
  - [X] как сделать группировку WHERE (name OR name OR name) AND (roles) AND (teams)
    попробовать первый шаблон через where, остальные через or_where
    первый элемент списка нужно будет вынести из reduce
  - [X] почему team_ids принимает строками, а role_ids не принимает
    потому что Employee -- это схема, там указаны типы, и Ecto может кастовать значения,
    а "employees_to_roles" -- это не схема, и Ecto не знает, как кастовать, и не кастует.

- [X] больше полей для поиска
  - [X] personal_id ilike %pid%
  - [X] date of birth from-to
  - [X] description ilike

- [X] валидация attrs по схеме

- [X] тесты


## Lesson 08

2023-11-02

- [X] добавить в форму все нужные поля
- [X] показывать ошибки валидации
- [X] показывать результаты поиска

- [X] ссылка на поиск в навигации
- [X] заголовки страницы для поиска и для результатов

- [X] тесты на поиск


## Lesson 09

2023-11-09

- [X] показать ошибки на форме поиска
  не относящиеся к конкретным полям

- [X] Lead for team


## Lesson 10

2023-11-14

- [X] Lead for team

## Lesson 11

2023-11-16

- [X] show team members
- [X] filter employees by roles


## Lesson 12

2023-11-28

Рассказать,
почему нет либы авторизации
почему генерация кода, а не библиотека.

У нас не будет login form, passwords
Будет внешняя авторизация, типа OAuth
которую мы сейчас всё равно не делаем
А делаем работу с сессией и ограничение доступа к страницам.

- [ ] Auth.
  - [ ] Login form
  - [ ] Session
  - [ ] Navigation разные до и после логина
  - [ ] Log out
  - [ ] Router, access to routes

## Lesson 13

2023-11-30

- [ ] тесты для авторизации
- [ ] generic система запросов


## Lesson 14

2023-12-05

- [ ] доделать тесты для авторизации

- [ ] generic система запросов
  - [ ] создать запрос кому-то (CRUD)
  - [ ] посмотреть запросы к себе


## Lesson 15

2023-12-07


## Lesson 16

2023-12-12


## Lesson 17

2023-12-19

## Lesson 18

2023-12-21

https://yzh44yzh.github.io/post/trace_dbg.html
http://ferd.github.io/recon/recon_trace.html

```
:recon_trace.calls({Teams, :_, :_}, 5)

13:56:28.469775 <0.1017.0> 'Elixir.BeTeam.Teams':get_employee(1)
13:56:28.471010 <0.1017.0> 'Elixir.BeTeam.Teams':list_teams([team_lead])
13:56:28.473437 <0.1017.0> 'Elixir.BeTeam.Teams':'get_team_type!'(2)
13:56:28.474020 <0.1017.0> 'Elixir.BeTeam.Teams':'get_team_type!'(1)

2> dbg:fun2ms(fun(_) -> return_trace() end).
[{'_',[],[{return_trace}]}]

ms = [{:_, [], [{:return_trace}]}]
:recon_trace.calls({Teams, :_, ms}, 5)

14:1:24.240122 <0.1084.0> 'Elixir.BeTeam.Teams':get_employee/1 --> {ok,#{id => 1,description => <<"The best dev ever">>,
      '__struct__' => 'Elixir.BeTeam.Teams.Employee',first_name => <<"Bill">>,
      lead_id => 3,
      team =>
          #{'__struct__' => 'Elixir.Ecto.Association.NotLoaded',
            '__cardinality__' => one,'__field__' => team,
            '__owner__' => 'Elixir.BeTeam.Teams.Employee'},
```

## Next

- [ ] Contacts
  phone, messenger
  one-to-many to employee

- [ ] build and run release

- [ ] timestamp without time zone -- fix that
  это когда будем добавлять какую-нибудь новую сущьность

- [ ] https://hexdocs.pm/phoenix/testing.html

- [ ] Department

- [ ] изменение позиции/отдела/менеджера
- [ ] какие изменения должны логироваться?
- [ ] история изменений

- [ ] авторизация
- [ ] права


- Др сотрудника + напоминание;
- Отпуск, day off - запрос, подтверждение, отклонение. История.
- Больничный -- уведомление. История.