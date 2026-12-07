---
title: Crystal Ball Cup
---

<script type="text/javascript">
MathJax = {
  tex: {
      inlineMath: [['$', '$']],
  },
  options: {
      enableMenu: false,
  },
  svg: {
      attributes: {
      pointerEvents: 'none'
      }
  }
};
</script>
<script
    type="text/javascript"
    id="MathJax-script"
    async src="https://cdn.jsdelivr.net/npm/mathjax@4/tex-svg.js">
</script>

## Years

[2025](./2025/)

[2026](./2026/)

[2027](./2027/)

## Format

You will be presented with a series of hypothetical events. For each event, you
will submit a probability $p \in [0, 1]$ that the event occurs before the end of
the year.

## Scoring

Your final score is the sum of your scores across all events. For each event,
your score for a submitted probability $p$ is given by the logarithmic scoring
rule:

$$
\mathsf{score}(p) =
\begin{cases}
  \ln p - \ln 0.5 & \text{if the event occurs} \\
  \ln (1 - p) - \ln 0.5 & \text{otherwise}
\end{cases}
$$
