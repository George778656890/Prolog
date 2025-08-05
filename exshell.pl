% exshell.pl

:- discontiguous rule/2.
:- dynamic known/2.

start :-
    write('Enter the knowledge base file name (with quotes and extension): '), nl,
    read(File),
    ( exists_file(File) ->
        consult(File),
        write('Knowledge base loaded. You can now enter your query (e.g., solve_farmer_problem.).'), nl
    ;
        write('Error: File not found.'), nl,
        fail
    ).


% Opposite sides
opp(e, w).
opp(w, e).

askable(none).  % placeholder for EXSHELL

% Initial and Goal States
initial_state(state(e,e,e,e)).
goal_state(state(w,w,w,w)).

% Safe states
safe(state(F, G, C, W)) :-
    (G = C ; F = G),
    (G = W ; F = G).

% --- Move rules encoded as rule/2 for EXSHELL

rule((move(state(F,G,C,W), state(F2,G,C,W)) :- 
    opp(F,F2), safe(state(F2,G,C,W))), 100).  % Farmer alone

rule((move(state(F,F,C,W), state(F2,F2,C,W)) :- 
    opp(F,F2), safe(state(F2,F2,C,W))), 100). % With goat

rule((move(state(F,G,F,W), state(F2,G,F2,W)) :- 
    opp(F,F2), safe(state(F2,G,F2,W))), 100). % With cabbage

rule((move(state(F,G,C,F), state(F2,G,C,F2)) :- 
    opp(F,F2), safe(state(F2,G,C,F2))), 100). % With wolf

% Describe moves (to explain solution)
rule((describe_move(state(F,F,C,W), state(F2,F2,C,W), 'Farmer takes goat') :- opp(F,F2)), 100).
rule((describe_move(state(F,G,F,W), state(F2,G,F2,W), 'Farmer takes cabbage') :- opp(F,F2)), 100).
rule((describe_move(state(F,G,C,F), state(F2,G,C,F2), 'Farmer takes wolf') :- opp(F,F2)), 100).
rule((describe_move(state(F,G,C,W), state(F2,G,C,W), 'Farmer crosses alone') :- opp(F,F2)), 100).

% solve_path/3 logic
rule((solve_path(State, [], _) :- goal_state(State)), 100).

rule((solve_path(State1, [Move | Rest], Visited) :-
    move(State1, State2),
    not(visited(State2, Visited)),
    solve_path(State2, Rest, [State2 | Visited]),
    describe_move(State1, State2, Move)), 100).

% visited/2 helper as a rule
rule((visited(S, [S|_])), 100).
rule((visited(S, [_|T]) :- visited(S, T)), 100).

% --- Entry point
solve_farmer_problem :-
    retractall(known(_,_)),
    initial_state(Initial),
    solve(solve_path(Initial, Steps, [Initial]), CF, [], 60),
    format('~nSolution found with confidence ~w:~n', [CF]),
    print_steps(Steps),
    build_proof(solve_path(Initial, Steps, [Initial]), Proof),
    write('Explanation: '), nl,
    write_proof(Proof).

print_steps([]).
print_steps([Step | Rest]) :-
    write('- '), write(Step), nl,
    print_steps(Rest).
