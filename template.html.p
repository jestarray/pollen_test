<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://unpkg.com/sanitize.css" rel="stylesheet" />
    <link rel="stylesheet" type="text/css" media="all" href="/styles.css" />
    <link rel="icon" href="/images/favicon.svg" type="image/svg+xml">
    <title>◊select['h1 doc]</title>
</head>

<body>
    <div class="container">
        <main class="main-wrapper">
            <nav>
            ◊(define prev-page (previous here))
            ◊when/splice[prev-page]{
            <div id="prev">← <a href="/◊|prev-page|"> ◊(select 'h1 prev-page)</a></div>}
            <div id="home"><a href="/index.html">Index</a></div>
            ◊(define next-page (next here))
            ◊when/splice[next-page]{
            <div id="next"><a href="/◊|next-page|">◊(select 'h1 next-page)</a> →</div>}
            ◊(define has-slides? (select 'section doc))
            ◊when/splice[has-slides?]{
                <div id="home"><a href="javascript:void(0)" onclick="slide_mode()">Slide Mode</a></div>
            }
            </nav>
            <article>
                ◊(->html doc #:splice? #t)
            </article>
        </main>
    </div>
</body>

</html>