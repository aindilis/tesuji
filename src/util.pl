% util.pl - Util predicates

:- module(util, [
	      trace_no_wait/0
	  ]).

trace_no_wait :-
    leash(-all),
    trace.
