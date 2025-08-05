% Base case: factorial of 0 is 1  
fact(0, 1).  

% Recursive case: factorial of N (when N> 0)  
fact(N, F) :-  
    N > 0,  
    N1 is N - 1,  
    fact(N1, F1),  
    F is N * F1.  


	

% positions(+Element, +List, -Positions)  
% Finds all indices where Element appears in List.  

positions(X, L, R) :-  positions(X, L, 1, R).  % 1 is an initial index

% Helper predicate with index accumulator  

positions(_, [], _, []).  % If list is empty, positions list is empty  

positions(X, [H|T], Index, [Index|Rest]) :-  
    H =:= X,             % If current element is equal to X  
    NextIndex is Index + 1,  
    positions(X, T, NextIndex, Rest).  
	
positions(X, [H|T], Index, Rest) :-  
    H =\= X,            % If current element is not equal to X  
    NextIndex is Index + 1,  
    positions(X, T, NextIndex, Rest).  