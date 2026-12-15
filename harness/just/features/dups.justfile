set allow-duplicate-recipes
set allow-duplicate-variables
v := "first"
v := "second"
r:
    echo first {{v}}
r:
    echo second {{v}}
