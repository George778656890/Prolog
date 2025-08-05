 % Define the graph arc
arc(a, b).  
arc(a, c).  
arc(b, d).  
arc(c, d).  
arc(c, z).  
arc(d, e).  
arc(e, z). 

% Main predicate: find acyclic path from Start to Goal
acyclicPath(Start, Goal, Path) :-
    path_helper(Start, Goal, [Start], PathRev),
    reverse(PathRev, Path).

% Helper predicate with visited tracking to perform the recursive search
path_helper(Node, Node, Path, Path).
path_helper(Current, Goal, Visited, Path) :-
    arc(Current, Next),
    \+ member(Next, Visited),          % Ensure acyclicity
    path_helper(Next, Goal, [Next|Visited], Path).
	
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
	
% Graph definition
arc(a, b, 3).
arc(b, c, 1).
arc(b, d, 5).
arc(c, d, 2).
arc(d, b, 2).

% Main predicate: find the shortest path and its cost
minimumPath(X, Y, Path, Cost) :-
    setof([P, C], path(X, Y, [X], P, 0, C), Paths),  %Collects all sorted, duplicate-free solutions to a query
    select_min(Paths, [Path, Cost]).

% Find a path from X to Y without cycles, with accumulated cost
path(Y, Y, Visited, Path, Cost, Cost) :-
    reverse(Visited, Path).    %Reverses a list
path(X, Y, Visited, Path, AccCost, Cost) :-
    arc(X, Z, C),
    \+ member(Z, Visited),                  % Avoid cycles
    NewCost is AccCost + C,
    path(Z, Y, [Z|Visited], Path, NewCost, Cost).

% Select the path with the minimum cost from the list
select_min([H], H).
select_min([[P1,C1],[_,C2]|T], Min) :-
    C1 =< C2,
    select_min([[P1,C1]|T], Min).
select_min([[_,C1],[P2,C2]|T], Min) :-
    C1 > C2,
    select_min([[P2,C2]|T], Min).
	
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Define vowels  
vowel(a).  
vowel(e).  
vowel(i).  
vowel(o).  
vowel(u).  

% Define consonants (anything not a vowel is considered a consonant for this program)  
consonant(Char) :-  
    atom(Char),  
    \+ vowel(Char).  

% --- Syllable Division Rules ---  

% Rule 1: Vowel-Consonant-Vowel (VCV) - Divide after the second vowel  
% syllable_divide(WordList, Syllable1, Syllable2)  
syllable_divide(WordList, Syllable1, Syllable2) :-  
    append(Prefix, [V1, C, V2 | Suffix], WordList),  
    vowel(V1),  
    consonant(C),  
    vowel(V2),  
    append(Prefix, [V1, C, V2], Syllable1),  
    Syllable2 = Suffix.  

% Rule 2: Vowel-Consonant-Consonant-Vowel (VCCV) - Divide between the two consonants  
syllable_divide(WordList, Syllable1, Syllable2) :-  
    append(Prefix, [V, C1, C2, V2 | Suffix], WordList),  
    vowel(V),  
    consonant(C1),  
    consonant(C2),  
    vowel(V2),  
    append(Prefix, [V, C1], Syllable1),  
    append([C2, V2 | Suffix], [], Syllable2). % Ensure Syllable2 is a list  

% Predicate to convert atom to list of characters  
atom_chars_list(Atom, Chars) :-  
    atom_chars(Atom, Chars).  

% Main predicate to divide a word  
divide_word(Word, Syllable1Atom, Syllable2Atom) :-  
    atom_chars_list(Word, WordList),  
    syllable_divide(WordList, Syllable1List, Syllable2List),  
    atom_chars(Syllable1Atom, Syllable1List),  
    atom_chars(Syllable2Atom, Syllable2List).  

% Helper to teach syllables - now just performs the division or fails  
teach_syllables(Word) :-  
    divide_word(Word, _, _). % Succeeds if division is possible, fails otherwise.   

