---- MODULE Contract ----
\* sync: 84449566a8f0847cfc4c388c9790a440d628883e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8444956
\* anchor accepted: verification/model.k:5@8444956
\* anchor post: verification/model.k:5@8444956
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,9,13,14,19}
Observed == {7,8,9,13,14,19}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8444956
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
