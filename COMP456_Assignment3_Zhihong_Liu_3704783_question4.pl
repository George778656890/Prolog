% --- Opposite shore ---
opposite(e, w).
opposite(w, e).

% --- State is safe if goat not left with wolf or cabbage unless farmer is there ---
safe((FP, GP, WP, CP)) :-
    (FP = GP ; GP \= WP),
    (FP = GP ; GP \= CP).

% --- Valid move from one state to another ---
move((FP, GP, WP, CP), (FP2, GP2, WP2, CP2)) :-
    opposite(FP, FP2),
    (
        (GP = FP, GP2 = FP2, WP2 = WP, CP2 = CP);  % Farmer takes goat
        (WP = FP, WP2 = FP2, GP2 = GP, CP2 = CP);  % Farmer takes wolf
        (CP = FP, CP2 = FP2, GP2 = GP, WP2 = WP);  % Farmer takes cabbage
        (GP2 = GP, WP2 = WP, CP2 = CP)             % Farmer goes alone
    ).

% --- DFS with cycle detection ---
dfs(Path) :- dfs((e,e,e,e), [], P), reverse(P, Path).

dfs((w,w,w,w), Visited, [(w,w,w,w)|Visited]).

dfs(State, Visited, Path) :-
    move(State, NextState),
    safe(NextState),
    \+ member(NextState, Visited),
    dfs(NextState, [State|Visited], Path).

% --- BFS with cycle detection ---
bfs(Path) :- bfs([[ (e,e,e,e) ]], RevPath), reverse(RevPath, Path).

bfs([[ (w,w,w,w) | T ] | _], [(w,w,w,w)|T]).

bfs([ [State | T] | Queue], Path) :-
    findall(
        [NextState, State | T],
        (
            move(State, NextState),
            safe(NextState),
            \+ member(NextState, [State | T])
        ),
        NewPaths
    ),
    append(Queue, NewPaths, UpdatedQueue),
    bfs(UpdatedQueue, Path).
