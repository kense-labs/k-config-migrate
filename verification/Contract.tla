---- MODULE Contract ----
\* sync: e407ad789f58930b2b8452b7c4f3a0a0dce40d10
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@e407ad7
\* anchor accepted: verification/model.k:5@e407ad7
\* anchor post: verification/model.k:5@e407ad7
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,9,13,14,19,26}
Observed == {7,8,9,13,14,19,26}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@e407ad7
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
