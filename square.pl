:- use_module(library(clpfd)).
:- use_module(library(reif)).
:- use_module(library(pure_input)).
:- use_module(library(dcg/basics)).

:- op(920,fy, *).

*_. 


read_case(CasePath,Input) :-
    phrase_from_file(match(Input), CasePath).

read_testcase(CasePath,Input) :-
    phrase_from_file(match_testcase(Input), CasePath).


match(Grid) -->
    matrix(Grid).

match_testcase(Grid-Output) -->
    matrix(Grid),
    integer(Output).

matrix([]) --> [].
matrix([GridH| GridT]) -->
    line(GridH),
    matrix(GridT).

line([]) --> eol.
line([H| T]) -->
    cell(H),
    line(T).

cell('#') --> "#".
cell('.') --> ".".

firstOf(X, [X| _]).

take_ml(N,L,TakenN) :- take(L,N,TakenN).

take([], 0, []).
take([FirstNH| T], N, TakenN) :-
    if_(    N = 0,
            TakenN = [],
            (   TakenN = [FirstNH| FirstNT],
                InductionVar #= N - 1,
                take(T, InductionVar, FirstNT)
            )
    ).

rest(N, List, RestOfList) :-
    take(List, N, TakenN),
    append(TakenN,RestOfList,List).

length_de(N, L) :- length(L, N).

% Checks if ContiguousSquare is part of Grid.
nsquares(Grid, ContiguousSquare) :-
    K #>= 2, 
    length(Grid, K),
    maplist(length_de(K), Grid),
    N #>= 2, N #=< K,
    indomain(N),
    length(ContiguousSquare, N),
    maplist(length_de(N), ContiguousSquare),
    append(_, GridTail, Grid),
    take(GridTail, N, SquareLines),
    maplist(rest(_), SquareLines, CutSquareLines),
    maplist(take_ml(N), CutSquareLines, ContiguousSquare).


% verifica se existe um quadrado de tamanho N na grid de tamanho NxN.
grid_is_square(Grid) :-
    length(Grid, N), maplist(length_de(N), Grid),
    firstOf(FirstLine, Grid),
    last(Grid, LastLine),
    firstOf('#', FirstLine),
    last(FirstLine, '#'),
    firstOf('#', LastLine),
    last(LastLine, '#').

solution(CasePath, N) :-
    read_case(CasePath, Grid),
    findall(
        1,
        (   nsquares(Grid, ContiguousSquare),
            grid_is_square(ContiguousSquare)
        ),
        Solutions
    ),
    length(Solutions, N).

run_testcase(CasePath, N) :-
    read_testcase(CasePath, Grid-N),
    findall(
        1,
        (   nsquares(Grid, ContiguousSquare),
            grid_is_square(ContiguousSquare)
        ),
        Solutions
    ),
    length(Solutions, N).

