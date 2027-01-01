# Functional design

(audience: agents)

A functional design says what a person does and sees: the value to them, the flows, what can go wrong. It never says how that is built.

Write it to `.functional-design/<name>.md`, one file per piece of work. The page holds three parts, in this order:

```text
## Value to Business
## Functional Design
## Question Log
```

It says what a person does and sees, never how it is built: no file path, no code, no function or table name.

## Before writing

The problem or the wish and the goal are known, and one kind of user is served. Else say what is missing and stop.

## Value to Business

```text
- **Pain point:** <what it costs the person today>        or   - **Gain:** <what the person wants and cannot have today>
	- **AaUser:** <the goal, as what the person can do>
	- **Target:** <figure to reach>
- **For the business:**
	- <value>
	- **Target:** <figure to reach>
- **Budget:** <what the work may cost>
- **Out of scope (proposed):** <what the work leaves out>
```

The reason stands first, then the story, then the target. Write `Pain point` for something that costs the person today and `Gain` for something new the person wants: never invent a pain for it. With both a pain and a gain, write one line for each, the pain first, with the `AaUser` and `Target` lines under the last of them. The first line comes from the problem or the wish, the story from the goal, and the value for the business follows from them. A page that has its pain point under the `AaUser` line is read as it is. A target or a budget is the person's: with none given, write `not set`. `(proposed)` is dropped once the person confirms or corrects the line, and a later run keeps a confirmed line without the mark.

## Functional Design

It holds three subsections, in this order: `### Flow Diagram`, `### User Stories` and `### What it will look like`. A page that has `### Result` and `### Edge Cases` is read as it is.

### Flow Diagram

The person's journey, once, as BPMN 2.0 in an `xml` block, with the user and the system as lanes. It shows:

- **Happy path** from start to end
- **Alternative paths** (gateways) for each decision point
- **Error paths** for each thing that can go wrong
- **Lanes** separating the user from the system and any third parties

The block stands right under the heading, and the flow is drawn nowhere else on the page. Three things are a choice of this format rather than of the standard:

- Two participants, `User` and `System`, each with its own process, neither executable.
- Every gateway exit carries its condition as its label.
- Leave the diagram-interchange coordinates out unless the flow has been moved by hand. A page that draws BPMN lays the flow out itself.

### User Stories

```text
- **US1** AaUser, I can <do one thing>
	- **Edge cases**
		- AaUser, <what happens>: <what I see>
```

One line for each thing the person does on the flow diagram, numbered so an estimate can name it. Every user task on the diagram belongs to a story.

### Edge cases

Every edge case found while working through the flows is nested under the story it belongs to, with what it does to the person. An edge case that touches several stories stands under the first of them, and is written once. A story with none has no `Edge cases` line, and the page keeps no list of edge cases of its own.

Work through the flow diagram with three test design techniques, then sweep what the flows depend on:

1. **Boundary value analysis** - empty inputs, maximum and minimum values, values exactly at a limit, two actions at once, slow or missing responses.
2. **Equivalence partitioning** - every gateway branch, the undecided condition, and the outside information a gateway reads being unavailable.
3. **State transition testing** - before the first action, never reaching the end, reaching it twice, back button, refresh, closing the page mid-flow, switching device, sending twice, autofill getting in the way.
4. **External dependencies** - an outside service is down, a payment is rejected, an email is not delivered, an upload is too large.

### What it will look like

What the person ends up with, shown rather than described: a text sketch in a code block with no language, a proof of concept or an example output.

## Question Log

| Question | Options | Decision | ADR |
| -------- | ------- | -------- | --- |

- At least two options, as a numbered list in one cell: `1. ...<br>2. ...`. With one workable approach, the other is to do nothing and accept the limit.
- The decision names the winning number and gives a one-line reason.
- A question the session cannot settle takes the recommended option, marked `(proposed)`, and is put to the person.
- The ADR is written with `/decision-records:adr`. Without that plugin the cell reads `not written: no decision-records plugin`.

## After writing

Every user task on the diagram has a story, every gateway has an edge case under a story, no separate list of edge cases is left, every question has its row.
