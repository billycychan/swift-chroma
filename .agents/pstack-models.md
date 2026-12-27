# pstack model configuration for Chroma. One line per role.
# `inherit-parent` omits the model override. In the cross-judge pool it skips the seat.
# Pass the model as `model` and the effort as `reasoning_effort` when delegation is authorized.
# defaults: 3
# budget: medium (high)
feature, refactoring: gpt-6.2-sol high
bug-fix: gpt-6.2-sol high
perf-issue: gpt-6.2-sol high
hillclimb: gpt-6.2-sol high
judgment and prose: gpt-6.2-sol high
arena runners: gpt-6.2-sol high, gpt-6.2-sol high, gpt-6.2-sol high
arena cross-judge pool: inherit-parent
swarm workers: gpt-6.2-sol high
interrogate reviewers: gpt-6.2-sol high, gpt-6.2-sol high, gpt-6.2-sol high
