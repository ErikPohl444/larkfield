# AI usage

## Tools and models used

OpenCode

Gemini 3.5 Flash Lite [due to free usage for a case study], otherwise I'd use one of the later Claude Opus versions.

Cursor

- 

## What I asked them to do

Data shape prompt. Make a prompt for Data shape based on my experience and particular areas of observation.

Data shape.  The prompt is far too long, but I wanted an evaluation of data types, rows, columns, an ERD using mermaid, and risk factors based on my experience with unrefined customer data.

Case-study initial framing prompt.  Prompt is too long for here, but worked iteratively with Gemini to craft an agent prompt to lay down an initial draft of the case study solution.

Asked Cursor to review the work of Gemini Flash 3.5 Flash Lite and then asked Gemini 3.5 Flash Lite what it thought of the results and asked it to fix the findings it agreed with.

- 

## What I checked myself, and how

Data shape prompt.  Reviewed the prompt.  Asked clarifying questions.  Submitted a series of revisions.

Data shape.  I check headers, review the customer's own documentation, look at non-string fields.  For larger files, I would have used Pandas, but these files were reasonable enough to get a good feel by eye.  

Case-study initial framing prompt.  Reviewed prompt in detail and iteratively corrected it. 

Case study revision prompt.  You always forget something, so I created a prompt to ensure the code handles multiple environments well, is built to accommodate future customer parameters [no logic or data assumptions], upleaes best practices I know about for some of the data discrepancies, includes a full code walkthrough and how to test document.

Reviewed all dbt seeds, models, and tests by hand to make sure I understood the code.  

- 

## Generated code or logic I relied on

profile_data.py
dbt seeds, models

- 

## Shortcuts or special cases I'm aware of 

Asking AI to check itself.  Using something like Cursor to review the work as a second set of eyes.  Asking AI to write out guides about the software for human review.

- 

## Known limitations
For some unknown reason, the model did not start out with a venv which I assume is common practice, so I interrupted it and asked it to use a venv.  This is why I read through the activity of the agent AI at all steps to make sure it is using best practices. 

Gemini 3.5 Flash Lite is frequently in high demand and so there is a risk of losing context if I need to restart open code when it has significant issues.  This can also slow down development in a way I didn't experience when using paid frontier models.

Gemini 3.5 Flash Lite: you get what you pay for :)

- 
