% farmer_kb.pl

:- dynamic known/2.

% Initial and goal states
initial(state(e, e, e, e)).   % (Farmer, Goat, Cabbage, Wolf)
goal(state(w, w, w, w)).

% Define opposite shores
opposite(e, w).
opposite(w, e).

% Rule for safe states (no goat with wolf or cabbage without farmer)
safe(state(F, G, C, W)) :-
    \+ (G = C, F \= G),   % goat and cabbage alone
    \+ (G = W, F \= G).   % goat and wolf alone

% Direction helper (for readable output)
direction(e, w, 'to west').
direction(w, e, 'back to east').

% Move rules with human-readable descriptions
move(state(F, G, C, W), state(F1, G, C, W), Desc) :-
    opposite(F, F1),
    direction(F, F1, Dir),
    format(atom(Desc), 'Farmer crosses alone ~w', [Dir]),
    safe(state(F1, G, C, W)).

move(state(F, F, C, W), state(F1, F1, C, W), Desc) :-
    opposite(F, F1),
    direction(F, F1, Dir),
    format(atom(Desc), 'Farmer takes goat ~w', [Dir]),
    safe(state(F1, F1, C, W)).

move(state(F, G, F, W), state(F1, G, F1, W), Desc) :-
    opposite(F, F1),
    direction(F, F1, Dir),
    format(atom(Desc), 'Farmer takes cabbage ~w', [Dir]),
    safe(state(F1, G, F1, W)).

move(state(F, G, C, F), state(F1, G, C, F1), Desc) :-
    opposite(F, F1),
    direction(F, F1, Dir),
    format(atom(Desc), 'Farmer takes wolf ~w', [Dir]),
    safe(state(F1, G, C, F1)).

% Path-finding: from current state to goal
path(State, State, _, [done]).
path(State1, State3, Visited, [MoveDesc | Moves]) :-
    move(State1, State2, MoveDesc),
    \+ member(State2, Visited),
    path(State2, State3, [State2 | Visited], Moves).

% User query: ask to solve the problem
solve_farmer_problem :-
    initial(Start),
    goal(Goal),
    path(Start, Goal, [Start], Moves),
    nl, write(' Solution steps:'), nl,
    print_moves(Moves),
    nl, write(' Explanation of how the solution was derived:'), nl,
    explain(Moves), nl.

% Print moves
print_moves([]).
print_moves([done]) :-
    write(' Reached Goal State!'), nl.
print_moves([Step | Rest]) :-
    write('- '), write(Step), nl,
    print_moves(Rest).

% Explain the reasoning behind each move
explain([done]) :-
    write('The farmer successfully moved all items without violating the constraints.'), nl.
explain([Move | Rest]) :-
    write('* Reason: '), explain_reason(Move), nl,
    explain(Rest).

% Reasoning for each move
explain_reason(Move) :-
    sub_string(Move, _, _, _, 'goat'), !,
    write('Goat must not be left with wolf or cabbage, so goat is moved or brought back.').
explain_reason(Move) :-
    sub_string(Move, _, _, _, 'cabbage'), !,
    write('Cabbage must not be left with goat, so it is moved while goat is away.').
explain_reason(Move) :-
    sub_string(Move, _, _, _, 'wolf'), !,
    write('Wolf must not be left with goat, so it is transported.').
explain_reason(Move) :-
    sub_string(Move, _, _, _, 'alone'), !,
    write('Farmer returns alone to make the next move.').
explain_reason(_) :-
    write('Strategic step to maintain safe state.').

% Instructions for user
print_instructions :-
    nl,
    write('=== Farmer Expert System ==='), nl,
    write('This expert system solves the problem of safely transporting a goat, wolf, and cabbage across a river.'), nl,
    write('After loading, use the following query:'), nl,
    write('?- solve_farmer_problem.'), nl,
    write('Use ; (semicolon) to get more solutions if available.'), nl,
    nl.
