% CPSC 449 - Programming Paradigms
% Assignment 4: Logic Programming with Prolog
% Gillian Sharp - 30142574

% =========================================================
% Question 1: List Operations
% =========================================================

% split_list(List, Pivot, Left, Right)
% Splits List into:
%   Left  = all elements =< Pivot
%   Right = all elements > Pivot
% The original order of elements is preserved.

split_list([], _, [], []).
split_list([H|T], Pivot, [H|Left], Right) :-
    H =< Pivot,
    split_list(T, Pivot, Left, Right).

split_list([H|T], Pivot, Left, [H|Right]) :-
    H > Pivot,
    split_list(T, Pivot, Left, Right).


% is_member_twice(Element, List)
% Succeeds only when Element appears exactly twice in List.

is_member_twice(Element, List) :-
    count_occurrences(Element, List, 2).

% count_occurrences(Element, List, Count)
% Counts how many times Element appears in List.

count_occurrences(_, [], 0).
count_occurrences(Element, [H|T], Count) :-
    Element == H,
    count_occurrences(Element, T, RestCount),
    Count is RestCount + 1.

count_occurrences(Element, [H|T], Count) :-
    Element \== H,
    count_occurrences(Element, T, Count).


% =========================================================
% Question 2: Binary Search Tree Validation
% =========================================================

% Tree representation:
%   empty
%   tree(Value, LeftSubtree, RightSubtree)

% is_bst(Tree)
% Succeeds if Tree is a valid binary search tree.
% For every node:
%   all values in the left subtree are smaller
%   all values in the right subtree are larger

is_bst(empty).
is_bst(tree(Value, Left, Right)) :-
    all_less(Left, Value),
    all_greater(Right, Value),
    is_bst(Left),
    is_bst(Right).

% all_less(Tree, Limit)
% Succeeds if every value in Tree is strictly less than Limit.

all_less(empty, _).
all_less(tree(Value, Left, Right), Limit) :-
    Value < Limit,
    all_less(Left, Limit),
    all_less(Right, Limit).

% all_greater(Tree, Limit)
% Succeeds if every value in Tree is strictly greater than Limit.

all_greater(empty, _).
all_greater(tree(Value, Left, Right), Limit) :-
    Value > Limit,
    all_greater(Left, Limit),
    all_greater(Right, Limit).


% tree_collect(Tree, List)
% Performs an in-order traversal:
%   left subtree, root, right subtree

tree_collect(empty, []).
tree_collect(tree(Value, Left, Right), List) :-
    tree_collect(Left, LeftList),
    tree_collect(Right, RightList),
    append_list(LeftList, [Value|RightList], List).


% =========================================================
% Question 3: Knowledge Base & Pathfinding
% =========================================================

% 1. Cargo Logistics Database
% Cities

city(calgary).
city(medicine_hat).
city(lethbridge).
city(red_deer).
city(edmonton).
city(st_albert).

% Connections (CityA, CityB, Distance)
% These are the direct roads given from the assignment.

connection(calgary, medicine_hat, 300).
connection(calgary, lethbridge, 210).
connection(calgary, red_deer, 150).
connection(edmonton, st_albert, 15).
connection(edmonton, red_deer, 160).
connection(red_deer, st_albert, 180).
connection(red_deer, medicine_hat, 420).
connection(lethbridge, medicine_hat, 170).

% road(CityA, CityB, Distance)
% Roads are bidirectional, so either direction is allowed.

road(A, B, D) :- connection(A, B, D).
road(A, B, D) :- connection(B, A, D).


% nearest_city(City, Nearest)
% Finds the closest directly connected city.
% A city is the nearest if there is no other directly connected city
% with a smaller distance.

nearest_city(City, Nearest) :-
    road(City, Nearest, Distance),
    \+ (
        road(City, Other, OtherDistance),
        Other \= Nearest,
        OtherDistance < Distance
    ).


% can_deliver(Start, End, MaxDistance, Route)
% Finds a route from Start to End such that:
%   - route is a list of visited cities
%   - total distance is =< MaxDistance
%   - no city is visited more than once (avoids cycles)

can_deliver(Start, End, MaxDistance, Route) :-
    path(Start, End, [Start], MaxDistance, Route, _).

% Base case: destination reached.
% Reverse the visited list to produce the route in forward order.

path(End, End, Visited, _, Route, 0) :-
    reverse_list(Visited, Route).

% Recursive case:
% Choose a neighboring city that has not been visited yet,
% continue searching from there, then add the road distance.

path(Current, End, Visited, MaxDistance, Route, TotalDistance) :-
    road(Current, Next, Distance1),
    \+ member_of(Next, Visited),
    path(Next, End, [Next|Visited], MaxDistance, Route, DistanceRest),
    TotalDistance is Distance1 + DistanceRest,
    TotalDistance =< MaxDistance.


% =========================================================
% Question 4: Sudoku
% =========================================================

% sudoku(Grid)
% Solves a standard 4x4 Sudoku grid.
% Rules:
%   - each row contains 1..4 with no repetition
%   - each column contains 1..4 with no repetition
%   - each 2x2 subgrid contains 1..4 with no repetition

sudoku([
    [A, B, C, D],
    [E, F, G, H],
    [I, J, K, L],
    [M, N, O, P]
]) :-
    % rows
    valid_group([A, B, C, D]),
    valid_group([E, F, G, H]),
    valid_group([I, J, K, L]),
    valid_group([M, N, O, P]),

    % columns
    valid_group([A, E, I, M]),
    valid_group([B, F, J, N]),
    valid_group([C, G, K, O]),
    valid_group([D, H, L, P]),

    % 2x2 subgrids
    valid_group([A, B, E, F]),
    valid_group([C, D, G, H]),
    valid_group([I, J, M, N]),
    valid_group([K, L, O, P]).

% valid_group(Group)
% Succeeds if Group contains exactly the numbers 1,2,3,4
% with no repetition.

valid_group([A, B, C, D]) :-
    member_1_4(A),
    member_1_4(B),
    member_1_4(C),
    member_1_4(D),
    all_distinct([A, B, C, D]).


% =========================================================
% Helper Predicates
% =========================================================

% append_list(List1, List2, Result)
% Custom append to avoid relying on built-in append/3.

append_list([], L, L).
append_list([H|T], L2, [H|Result]) :-
    append_list(T, L2, Result).

% member_of(Element, List)
% Succeeds if Element is in List.

member_of(X, [X|_]).
member_of(X, [_|T]) :-
    member_of(X, T).

% reverse_list(List, Reversed)
% Reverses a list using an accumulator.

reverse_list(List, Reversed) :-
    reverse_acc(List, [], Reversed).

reverse_acc([], Acc, Acc).
reverse_acc([H|T], Acc, Reversed) :-
    reverse_acc(T, [H|Acc], Reversed).

% member_1_4(Value)
% Restricts Sudoku values to 1,2,3,4.

member_1_4(1).
member_1_4(2).
member_1_4(3).
member_1_4(4).

% all_distinct(List)
% Succeeds if all elements of List are different.

all_distinct([]).
all_distinct([H|T]) :-
    not_in(H, T),
    all_distinct(T).

% not_in(Element, List)
% Succeeds if Element does not occur in List.

not_in(_, []).
not_in(X, [H|T]) :-
    X \= H,
    not_in(X, T).