# Agent follows written Playbooks instead of scripted selectors

Publishing to each Destination kind is described in a markdown Playbook that the agent follows while reading the live page, rather than a fixed automation script with hard-coded selectors. Social network UIs change often; an agent that reads the page adapts where a script breaks. We pay in speed and tokens per Publication, and may later extract stable, repetitive steps (such as file upload) into scripts.
