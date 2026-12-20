---- MODULE Contract ----
\* sync: 5721f614e32d55831b0ed50a1692375605d60938
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@5721f61
\* anchor accepted: verification/model.k:5@5721f61
\* anchor post: verification/model.k:5@5721f61
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,5}
Observed == {1,2,3,4,5}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@5721f61
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
