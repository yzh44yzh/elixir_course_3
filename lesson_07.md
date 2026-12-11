# Lesson 07

## Search Condition

Group where like this:
WHERE (name OR name OR name) AND (roles) AND (teams)

```
defp name_pattern_conditions(base_query, name_patterns) do
  [first_pattern | rest_patterns] = name_patterns

  base_query =
    from [e, _] in base_query,
      where: ilike(e.first_name, ^first_pattern),
      or_where: ilike(e.last_name, ^first_pattern),
      or_where: ilike(e.surname, ^first_pattern)

  Enum.reduce(
    rest_patterns,
    base_query,
    fn name_pattern, curr_query ->
      from [e, _] in curr_query,
        or_where: ilike(e.first_name, ^name_pattern),
        or_where: ilike(e.last_name, ^name_pattern),
        or_where: ilike(e.surname, ^name_pattern)
    end
  )
end
```

Почему team_ids принимает строками, а role_ids не принимает?
Потому что Employee -- это схема, там указаны типы, и Ecto может кастовать значения,
а "employees_to_roles" -- это не схема, и Ecto не знает, как кастовать, и не кастует.

## More search fields

- personal_id
- date of birth
- description
