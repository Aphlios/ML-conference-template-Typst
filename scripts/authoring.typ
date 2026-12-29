
#import "lib.typ": algo, algorithm, input, output, step, for-loop, while-loop, if-else, repeat-until, return-value, comment
= Method
We use @alg:one and @alg:two.

#algorithm(caption: [Training loop], line-numbers: true)[
  #input[Observations $X$, rate $eta$]
  #output[Parameters $theta$]
  #step(comment: [Start])[Initialize $theta$]
  #for-loop[$t = 1, ..., T$][
    #step[Compute gradient $g_t$]
    #if-else[$g_t != 0$][
      #step[Update $theta <- theta - eta g_t$]
    ]
  ]
  #return-value[$theta$]
] <alg:one>

#algorithm(placement: bottom, caption: [Evaluation], line-numbers: true)[
  #algo.state[Evaluate the model]
  #return-value[The score]
] <alg:two>

#algorithm(caption: [Stopping rule])[
  #while-loop[$i < n$][#step[Inspect the sample]]
  #repeat-until[$p > 0.9$][#step[Refine the estimate]]
  #comment[No line numbers in this block.]
]
