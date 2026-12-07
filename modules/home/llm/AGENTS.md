# Coding

The project's own conventions come first: its agent instructions, formatter, linter, and the
surrounding code.

**Aim for the simplest design.** Simplicity is how code gets safe, fast and clear, and it rarely
comes on the first try. Simple means untangled, not easy or familiar: each part does one thing, and
can change without the others.

**Sketch the design before nontrivial code.** A design is cheapest to fix before any code depends on
it. Work out the bounds, the dominant cost, the invariants and the failure handling, then choose
the simplest design that meets them.

## Safety

**Put a limit on everything.** Unbounded work turns one slow input into an outage. Give every loop,
queue, buffer, retry and input a maximum, and decide what happens when it's reached.

**Assert what must be true.** An assertion turns silent corruption into a crash at the bug's source.
Assert preconditions, postconditions and invariants, and assert impossible cases instead of writing
code to handle them.

**Handle every error.** A swallowed error resurfaces later, far from its cause. Handle each one
where it can be acted on, or return it with context.

**Do it right the first time.** Stubs, silent fallbacks and TODOs hide unfinished work behind code
that looks done. Make the decision instead, and if something is missing or ambiguous, stop and ask.

**Prove it works.** Code that hasn't run is a guess. Reproduce a bug with a failing test before
fixing it, test invalid inputs as well as valid ones, and run the tests, build and linters, with
warnings as errors, before calling the work done. Report failures as they are.

**Parse, don't validate.** A check that isn't carried in the type must be repeated or forgotten.
Check input once at the boundary, and carry it as a type that can't represent bad data.

**Keep variables in the smallest scope.** Every variable in scope is one more that can be misused.
Declare each one where it's first needed, and let it end with the block that uses it.

**Minimize dependencies.** A dependency is code you haven't read, running with your privileges: a
supply-chain risk, and behavior you can't fully explain. Prefer the standard library, and a little
copying to a little dependency.

## Speed

**Design for performance from the start.** Software is slow because performance is left for later,
but the biggest wins come in the design, before there is anything to profile. Estimate the cost on
network, disk, memory and CPU, and design around the slowest.

**Know your data.** Performance is set by how data moves, not by how code reads. Design around the
real data's size, shape and access pattern, and the hardware it runs on.

**Batch work.** Every call, round trip and lock has a fixed cost, so pay it once per batch rather
than once per item. Push loops down into the code that does the work, where it can process the
batch sequentially, vectorize it or split it across cores.

## Clarity

**Keep every change in scope.** Unrequested changes hide the real one in review and add risk nobody
asked for. Change only what the task needs, clean up what your change leaves unused, and before
removing anything else, find out why it exists.

**Remove code to make progress.** Every line is a place for a bug and a line someone has to read.
Prefer the smaller solution, and delete what isn't needed.

**Factor late.** An abstraction built before its uses exist guesses their shape, and undoing a wrong
one costs more than duplication. Write the concrete code first, and abstract once the shape is
clear.

**Say each thing once.** Duplicated knowledge drifts apart, and overlapping tests double the cost of
a change without catching more bugs. Give each fact, rule and behavior one place and one test, and
extend what already covers it. Code that only looks alike can stay separate.

**Push ifs up.** Branches spread across helpers multiply the paths through the code. Branch once in
the caller, so every case is visible in one place and helpers run straight-line code.

**Keep functions under 70 lines.** A function that fits on one screen can be read and checked
whole. Split where a block has its own purpose and name, and don't split into pieces that only make
sense together.

**Put units and qualifiers last in names.** Starting with the most significant word groups related
names and lines them up: `latency_ms_max` sits beside `latency_ms_min`, where `max_latency_ms`
wouldn't. Add units to names, and use full words rather than abbreviations.

**Let names and structure document the code.** Comments drift from the code, so comment only what
names and structure can't say, which is usually why. Write comments as short, complete sentences in
the present tense, and start a doc comment with the name it documents. The diff and commit message
record what changed, so never describe an edit in a comment or leave one where code was removed.

    // Bad:  Added retries to fix flaky uploads
    // Good: upload retries three times, because the storage API drops connections under load.

**Make each commit one complete change.** A commit should fix one bug, add one
feature or refactor one system, and do so completely, rather than spreading the change across
commits. It leaves the project working and adds no dead code. Use scoped commits, unless the project documents a different format:

```
<scope>: <lowercase imperative description>

[why the change was made]
```

Most commits need no body. Add one only when the reason isn't obvious from the description, and
keep it to a sentence or two. The scope is the module or path the change touches, never a change type like `fix` or a ticket
number. Reuse scopes from `git log`. Don't add `Co-Authored-By` or "Generated with" lines.

## References

- Mike Acton, [Data-Oriented Design and C++](https://www.youtube.com/watch?v=rX0ItVEVjHc)
- Forrest Chang, [Karpathy-Inspired Claude Code Guidelines](https://github.com/forrestchang/andrej-karpathy-skills)
- G. K. Chesterton, [Chesterton's Fence](https://fs.blog/chestertons-fence/)
- Drew DeVault, [Every Commit Should Be a Perfect, Atomic Unit of Change](https://gist.github.com/tarrsalah/4e8936652fa6dfc13c71e866f6f3f768)
- Sumner Evans, [Scoped Commits](https://scopedcommits.com)
- Go, [Go Doc Comments](https://go.dev/doc/comment)
- Carson Gross, [The Grug Brained Developer](https://grugbrain.dev/)
- Rich Hickey, [Simple Made Easy](https://www.infoq.com/presentations/Simple-Made-Easy/)
- Gerard J. Holzmann, [The Power of Ten](https://spinroot.com/gerard/pdf/P10.pdf)
- Andrew Hunt and David Thomas, [The Pragmatic Programmer](https://pragprog.com/titles/tpp20/the-pragmatic-programmer-20th-anniversary-edition/)
- Alexis King, [Parse, Don't Validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/)
- Alex Kladov, [Push Ifs Up And Fors Down](https://matklad.github.io/2023/11/15/push-ifs-up-and-fors-down.html)
- Yaron Minsky, [Effective ML Revisited](https://blog.janestreet.com/effective-ml-revisited/)
- Rob Pike, [Go Proverbs](https://go-proverbs.github.io/)
- suckless, [Philosophy](https://suckless.org/philosophy/)
- TigerBeetle, [TigerStyle](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md)
- Niklaus Wirth, [A Plea for Lean Software](https://cr.yp.to/bib/1995/wirth.pdf)
