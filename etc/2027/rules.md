# Crystal Ball Cup 2027

## Format

You will be presented with a series of hypothetical events. For each event, you
will have one minute to submit a probability $p \in [0, 1]$ that the event
occurs before the end of 2027.

You may not consult external resources. You may not collude with other
participants to affect the outcome of any event.

## Scoring

Your final score is the sum of your scores across all events. For each event, your score
for a submitted probability $p$ is given by the logarithmic scoring rule:

$$
\mathsf{score}(p) =
\begin{cases}
\ln p - \ln 0.5 & \text{if the event occurs} \\
\ln (1 - p) - \ln 0.5 & \text{otherwise}
\end{cases}
$$

\begin{center}
\begin{tikzpicture}
  \begin{axis}[
      xlabel={$p$},
      ylabel={score},
      legend style={at={(1.05,1)},anchor=north west},
      width=0.5\linewidth,
      domain=0.005:0.995,
      samples=100,
      ymin=-4.5, ymax=1.5,
      colormap/viridis
    ]
    \addplot[thick, color of colormap={800}] {ln(x) - ln(0.5)};
    \addlegendentry{Event occurs}

    \addplot[thick, color of colormap={200}] {ln(1-x) - ln(0.5)};
    \addlegendentry{Event does not occur}
  \end{axis}
\end{tikzpicture}
\end{center}

## Prize and Punishment

The participant who finishes in first place wins the Crystal Ball and holds it
until the following year's winner is decided. The winner also helps me curate
events for the 2028 Crystal Ball Cup.

The participant who finishes in last place must cover this year's hosting costs.
The loser also helps me emcee the 2028 Crystal Ball Cup.

## 

\begin{center}
\Large\href{https://live.crystalballcup.com}{live.crystalballcup.com}
\end{center}
