# Design a page or an app

Without direction, models produce the same page: card grid, gradient, rounded boxes.
[Impeccable](https://github.com/pbakaus/impeccable) is a free Codex skill that sets a direction
first and then critiques the result.

## Install it, once per project

It needs Node.js. In the project folder:

```text
npx impeccable install
```

Accept the design hook when it asks. Then restart Codex, open `/hooks`, read the hook and approve it.
Run `$impeccable init` to record the audience, tone and brand. The skill's README explains its
anonymous telemetry and how to turn it off.

## Design something new

```text
$impeccable Design <page or screen>.

Who uses it: <person and situation>
What they need to do: <one main action>
How it should feel: <three words>
Sites or objects I like, and why: <links or descriptions>
What I don't want: <things you're tired of>

Use real content, not placeholder text. Before you write code, show me three directions that differ in
layout and type, not only in color. Recommend one and wait for me to choose.
```

## Critique and finish

```text
$impeccable critique <page>
```

```text
$impeccable polish <page>. Then open it in a browser at 390 and 1440 pixels wide, look at screenshots
of both, and fix what looks wrong. Check keyboard focus, contrast, long text, and the empty, loading
and error states.
```
