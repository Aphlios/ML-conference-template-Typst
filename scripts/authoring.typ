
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

#import "lib.typ": subfigures, subfigure, subtables, subtable, refs, listing
= Evidence <sec:trial>

We compare @child:a with @child:b in @group. See #refs(<child:a>,<child:b>) and #refs(<sec:trial>, <eq:one>).

#subfigures(
  subfigure(label: <child:a>, caption: [Sample A], alt: "A red box")[#rect(width: 80%, height: 15pt, fill: red)],
  subfigure(label: <child:b>, caption: [Sample B], alt: "A blue box")[#rect(width: 80%, height: 15pt, fill: blue)],
  caption: [Overview.],
) <group>

#subtables(
  subtable(label: <sub:t>, caption: [Trial A])[#table(columns: 2,[X],[Y])],
  subtable(label: <sub:u>, caption: [Trial B])[#table(columns: 2,[A],[B])],
  caption: [Comparison.],
) <tab:all>

$ a=b $ <eq:one>
$ b=c $ <eq:two>
$ a=c $ <eq:three>

See @sub:t and #refs(style: "short", <eq:one>,<eq:two>,<eq:three>).
Compare @snippet.

#listing("def train(x):\n    return x + 2", lang: "python", line-numbers: true, caption: [Source code]) <snippet>

#subfigures(
  subfigure(label: <second:a>, caption: [Repeated trial], alt: "A second trial")[#rect(width: 85%, height: 10pt)],
  subfigure(label: <second:b>, caption: [Control], alt: "A control")[#rect(width: 85%, height: 10pt)],
  placement: top, scope: "parent", caption: [Repeatability.],
) <second>
Finally, see @second:a and #refs(style: "long", <group>, <second>).

#listing("start\nfinish", caption: [Final check], line-numbers: true, start: 40) <last-listing>

#listing(caption: [Plain example])[
  #raw("print(value)", block: true)
]

#figure(raw("native()", block: true), caption: [Native raw block.]) <raw:last>
See #refs(<last-listing>, <raw:last>).
