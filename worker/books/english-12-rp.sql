DELETE FROM chunks_fts WHERE rowid IN (SELECT id FROM chunks WHERE book_id = 'english-12-rp');
DELETE FROM chunks WHERE book_id = 'english-12-rp';
INSERT OR REPLACE INTO books (id, subject, title, grade, part, pdf_url, pages) VALUES ('english-12-rp', 'english', 'English for Palestine 12 - Reading Plus', '12', NULL, 'https://yhejazi2016.github.io/tawjihi-exams/data/books/english-12-rp.pdf', 65);
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 1, 'State of Palestine
NEW
Ministry of Education
English
 EDITION
for
 Palestine
 PUPIL’S BOOK 12 Reading Plus');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'state of palestine new ministry of education english edition for palestine pupil s book 12 reading plus');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 2, 'Authorship & Curriculum Supervisory Committee
 Mr Ali Manassra (General Supervision) Ministry of Education
 Mrs Reem Ayoush (Coordinator) Ministry of Education
 Mr Othman Diab Amer Birzeit University
 Dr Samir M Rammal Birzeit University
 Dr Hazem Y Najjar Bethlehem University
 Ms Rula Naji Khalil Ministry of Education
 Mr Hassan Karableyeh Ministry of Education
 Mrs Ruqayyah Abdul-Rahman Abu Al-Rub Ministry of Education
 Mr Yahia Tenih Ministry of Education
 Mrs Oraib Ramadan Khammash Ministry of Education
Authorship Supervisory Committee (original edition)
 Dr Hazem Y Najjar (Head) Bethlehem University
 Dr Salem Aweiss Birzeit University
 Dr Omar Abu Al-Hummos Al-Quds University
 Mr Othman Diab Amer (Rapporteur) Ministry of Education
English Language Curriculum Team (original edition)
 Dr Hazem Y Najjar Bethlehem University
 Dr Salem Aweiss Birzeit University
 Dr Omar Abu Al-Hummos Al-Quds University
 Dr Odeh J Odeh Al-Najah University
 Dr Samir M Rammal Hebron University
 Dr Nazmi Al-Masri Gaza Islamic University
 Ms I’tidal Abu Hamdiyah Ministry of Education
 Ms Majedah Dajani Ministry of Education
 Mr Imad Jabir Hebron University
 Mr Suhail Murtaja Ministry of Education
 Mr Othman Diab Amer (Rapporteur) Ministry of Education
2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'authorship curriculum supervisory committee mr ali manassra general supervision ministry of education mrs reem ayoush coordinator ministry of education mr othman diab amer birzeit university dr samir m rammal birzeit university dr hazem y najjar bethlehem university ms rula naji khalil ministry of education mr hassan karableyeh ministry of education mrs ruqayyah abdul rahman abu al rub ministry of education mr yahia tenih ministry of education mrs oraib ramadan khammash ministry of education authorship supervisory committee original edition dr hazem y najjar head bethlehem university dr salem aweiss birzeit university dr omar abu al hummos al quds university mr othman diab amer rapporteur ministry of education english language curriculum team original edition dr hazem y najjar bethlehem university dr salem aweiss birzeit university dr omar abu al hummos al quds university dr odeh j odeh al najah university dr samir m rammal hebron university dr nazmi al masri gaza islamic university ms i tidal abu hamdiyah ministry of education ms majedah dajani ministry of education mr imad jabir hebron university mr suhail murtaja ministry of education mr othman diab amer rapporteur ministry of education 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 3, 'Contents
Title Topics and Contexts Writing Page
1 Making changes • New Year customs in different countries Rewriting a letter 4
 • Making and keeping resolutions Replying to a letter
 • Dealing with unfamiliar vocabulary Writing resolutions
 • Question words with the suffix -ever
 • Compound adjectives and verbs
Literature A: Romeo and Juliet 16
Progress test 1 (Units 1) 22
2 Money talks • The positives and negatives of money Writing a formal letter 26
 • Headlines Completing a proposal
 • Synonyms form
 • Rich/poor divide Comparing formal and
 • A history of money informal writing
 • Noun phrases with the + adjective
3 Past history? • Different views of history Writing short 38
 • The Palestinian Nakba and Diaspora biographies
 • The work of President Yasser Arafat and
 Palestinian intellectuals
 • Non-literal or figurative language
Literature B: Romeo and Juliet 50
Progress test 2 (Units 3) 54
Wordlist 58
Writing samples 60
3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'contents title topics and contexts writing page 1 making changes new year customs in different countries rewriting a letter 4 making and keeping resolutions replying to a letter dealing with unfamiliar vocabulary writing resolutions question words with the suffix ever compound adjectives and verbs literature a romeo and juliet 16 progress test 1 units 1 22 2 money talks the positives and negatives of money writing a formal letter 26 headlines completing a proposal synonyms form rich poor divide comparing formal and a history of money informal writing noun phrases with the adjective 3 past history different views of history writing short 38 the palestinian nakba and diaspora biographies the work of president yasser arafat and palestinian intellectuals non literal or figurative language literature b romeo and juliet 50 progress test 2 units 3 54 wordlist 58 writing samples 60 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 4, '1
UNIT
Making changes
 1 Read the texts. Then look at the pictures and discuss the questions in pairs or small groups.
 1 Which picture goes with which text? Text 1    Text 2    Text 3
 2 What do the pictures show?
 3 Which countries do you think the texts might be about?
1 For people all over the world, New Year is the most important time of the year.
 Many people paint their front doors red in preparation. Dragons and fireworks are also part of
 celebrating the New Year period, which can last as long as two weeks, starting on the first day
 of the lunar month and continuing till the moon is at its brightest.
2 New Year (sometimes called Hogmanay) is a more important occasion in than
 other parts of the UK. Many of the customs, like ‘first-footing’, have been adopted in other
 English-speaking countries.
3 Unlike in some other countries, New Year is a public holiday in this North African country
 ( ); people mark the occasion by holding joint prayers and other rituals in mosques
 as an expression of gratitude to God. They also visit the homes of their extended families to
 exchange New Year wishes.
a b c');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 unit making changes 1 read the texts then look at the pictures and discuss the questions in pairs or small groups 1 which picture goes with which text text 1 text 2 text 3 2 what do the pictures show 3 which countries do you think the texts might be about 1 for people all over the world new year is the most important time of the year many people paint their front doors red in preparation dragons and fireworks are also part of celebrating the new year period which can last as long as two weeks starting on the first day of the lunar month and continuing till the moon is at its brightest 2 new year sometimes called hogmanay is a more important occasion in than other parts of the uk many of the customs like first footing have been adopted in other english speaking countries 3 unlike in some other countries new year is a public holiday in this north african country people mark the occasion by holding joint prayers and other rituals in mosques as an expression of gratitude to god they also visit the homes of their extended families to exchange new year wishes a b c');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 4, 'What to do with words you don’t ⌘ Reading skill reminder
 know To help you decide what a new word in a
 When you find a new word in a text, it is text means, ask yourself questions like
 usually best to continue reading at first. For these:
 example: • What kind of word is it (noun, verb, etc.)?
 • Do you know what ‘first-footing’ is in Text 2? • If it’s a noun, is it singular, plural, uncountable?
 • Can you understand the sentence without • If it’s an adjective, does it seem to be
 knowing what it means? positive or negative?
 • Does it (or part of it) look like a word you
 If necessary, try and decide more or
 already know?
 less what the word means instead of
 immediately looking in a dictionary. • Are there any other words in the sentence
 that help to explain it?
4 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'what to do with words you don t reading skill reminder know to help you decide what a new word in a when you find a new word in a text it is text means ask yourself questions like usually best to continue reading at first for these example what kind of word is it noun verb etc do you know what first footing is in text 2 if it s a noun is it singular plural uncountable can you understand the sentence without if it s an adjective does it seem to be knowing what it means positive or negative does it or part of it look like a word you if necessary try and decide more or already know less what the word means instead of immediately looking in a dictionary are there any other words in the sentence that help to explain it 4 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 5, 'Period 1 / Reading and comprehension
2 Decide more or less what the missing words in the sentences mean, using the questions
 in the reminder box.
 1 Children are sometimes frightened of the that people wear.
 2 It was outside, so we lit the fire and stayed inside.
 3 What I like about her is her to other people.
 4 He was to find that they’d gone without him.
 5 Some of the other students me for not knowing the answer.
3 Look at these words from the texts on page 4. Decide which meaning makes the best
 sense in the sentence.
 1 lunar (Text 1) A connected with the moon B a fixed time or period
 2 occasion (Text 2) A to happen B a special time or event
 3 mark (Text 3) A a cross or tick made with B to show that something is
 a pen or pencil different from normal
 4 joint (Text 3) A connected B not individual
 5 gratitude (Text 3) A thanks B greatness
4 Read the beginning of an article about New Year traditions in different cultures.
 Then complete the tasks below.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 2 decide more or less what the missing words in the sentences mean using the questions in the reminder box 1 children are sometimes frightened of the that people wear 2 it was outside so we lit the fire and stayed inside 3 what i like about her is her to other people 4 he was to find that they d gone without him 5 some of the other students me for not knowing the answer 3 look at these words from the texts on page 4 decide which meaning makes the best sense in the sentence 1 lunar text 1 a connected with the moon b a fixed time or period 2 occasion text 2 a to happen b a special time or event 3 mark text 3 a a cross or tick made with b to show that something is a pen or pencil different from normal 4 joint text 3 a connected b not individual 5 gratitude text 3 a thanks b greatness 4 read the beginning of an article about new year traditions in different cultures then complete the tasks below');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 5, 'There are many different customs connected with the New Year, varying from country to country, or
 from culture to culture.
 For Chinese people all over the world, New Year is the most important event in the calendar. It begins
 on the first day of the month, which has the darkest night, and continues till the full moon 15 days
 later. There are many traditions, most of them involving the colour red. During the celebrations,
 people wear red clothes and children are given red envelopes containing ‘lucky money’. Red is the
 symbol of fire, which is believed to drive away bad luck. This also explains the popularity of fireworks,
 which are supposed to frighten away bad spirits with their combination of noise, fire and brightness.
 New Year is a time for families to get together and people often travel long distances to be with their
 families. Food also plays an important part, especially the big family meal on the evening before the
 New Year begins (New Year’s Eve).
1 ‘Red is the symbol of fire.’ What do you think a symbol is?
 A a small piece of something larger B something that stands for an idea
 C a thing which is the same as something else
 1
 2 Work in pairs or small groups. Discuss what symbols 1–4 stand for.
 What do they symbolise?
 1 The dove carrying an olive branch symbolises . 2
2 The balanced scales symbolise .
3 For Muslims, the crescent symbolises . 3
4 For Palestinians, the kuffiyeh symbolises .
3 Compare your ideas with other pairs or groups.
 4
 Unit 1 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'there are many different customs connected with the new year varying from country to country or from culture to culture for chinese people all over the world new year is the most important event in the calendar it begins on the first day of the month which has the darkest night and continues till the full moon 15 days later there are many traditions most of them involving the colour red during the celebrations people wear red clothes and children are given red envelopes containing lucky money red is the symbol of fire which is believed to drive away bad luck this also explains the popularity of fireworks which are supposed to frighten away bad spirits with their combination of noise fire and brightness new year is a time for families to get together and people often travel long distances to be with their families food also plays an important part especially the big family meal on the evening before the new year begins new year s eve 1 red is the symbol of fire what do you think a symbol is a a small piece of something larger b something that stands for an idea c a thing which is the same as something else 1 2 work in pairs or small groups discuss what symbols 1 4 stand for what do they symbolise 1 the dove carrying an olive branch symbolises 2 2 the balanced scales symbolise 3 for muslims the crescent symbolises 3 4 for palestinians the kuffiyeh symbolises 3 compare your ideas with other pairs or groups 4 unit 1 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 6, 'Period 2 / Reading and comprehension
1 Read the rest of the article you started in Period 1. Then complete the tasks below.
A lot of the New Year ‘traditions’ in countries like England, Australia and the USA are actually
 Scottish in origin. These include joining hands and singing the Scottish song Auld Lang Syne (which
 means something like ‘for the old times’).
Another custom, which is less popular now, is ‘first-footing’. To bring good luck to a house, the first
 5 person to visit it (entering by the front door and leaving by the back door) should be a tall, dark-
 haired man carrying a piece of coal for the fire, some salt, some bread and something to drink.
 These symbolise warmth, flavour and of course food. More generally, it is usual, as in China, to clean
 the whole house on the day before New Year, and to make sure you have paid back any money you
 owe to others before midnight.
10 Like other Muslim countries, Egypt uses the Islamic calendar and the New Year marks the migration
 (Hijra) of Prophet Mohammad ( ) from Mecca to Medina. The New Hijra Year can’t begin until the
 appearance of the new moon of Muharram is officially announced. Although modern technology
 now makes it possible to find this out well in advance, the new year moon should be observed with
 the naked eye.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 read the rest of the article you started in period 1 then complete the tasks below a lot of the new year traditions in countries like england australia and the usa are actually scottish in origin these include joining hands and singing the scottish song auld lang syne which means something like for the old times another custom which is less popular now is first footing to bring good luck to a house the first 5 person to visit it entering by the front door and leaving by the back door should be a tall dark haired man carrying a piece of coal for the fire some salt some bread and something to drink these symbolise warmth flavour and of course food more generally it is usual as in china to clean the whole house on the day before new year and to make sure you have paid back any money you owe to others before midnight 10 like other muslim countries egypt uses the islamic calendar and the new year marks the migration hijra of prophet mohammad from mecca to medina the new hijra year can t begin until the appearance of the new moon of muharram is officially announced although modern technology now makes it possible to find this out well in advance the new year moon should be observed with the naked eye');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 6, '15 New Year is widely celebrated with visits to family and friends. In many different parts of the country,
 special religious chanting troupes organise performances in praise of Prophet Mohammad and in
 commemoration of his Hijra. For many, though, this period is a time for prayer and quiet thought,
 concentrating on what you have done wrong in the past year and how you need to change in the next.
Whatever culture you look at, there seems to be one idea that underlies many of the New Year customs:
 20 the idea of a new beginning, of leaving one period behind and looking forward to the coming one.
1 Replace the underlined parts of the sentences with words or phrases from the text. (The sentences are
 in the same order as the words in the text.)
 1 I’m not sure how much I have borrowed and need to pay back to my parents.
2 At this time of year, performing groups of dancers, etc. visit the town.
 3 He wrote several poems expressing admiration for God.
 4 This event takes place in order to remember the life of a national hero.
2 ‘A lot of the New Year “traditions” in countries like England, Australia and the USA are actually
 Scottish in origin.’
 1 The phrase Scottish in origin means that
 A the traditions first started in Scotland.
 B the traditions came to Scotland from other countries.
 2 The writer puts inverted commas round the word ‘traditions’ to show that
 A the word is a quotation from somewhere else.
 B the customs don’t really come from the countries mentioned.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '15 new year is widely celebrated with visits to family and friends in many different parts of the country special religious chanting troupes organise performances in praise of prophet mohammad and in commemoration of his hijra for many though this period is a time for prayer and quiet thought concentrating on what you have done wrong in the past year and how you need to change in the next whatever culture you look at there seems to be one idea that underlies many of the new year customs 20 the idea of a new beginning of leaving one period behind and looking forward to the coming one 1 replace the underlined parts of the sentences with words or phrases from the text the sentences are in the same order as the words in the text 1 i m not sure how much i have borrowed and need to pay back to my parents 2 at this time of year performing groups of dancers etc visit the town 3 he wrote several poems expressing admiration for god 4 this event takes place in order to remember the life of a national hero 2 a lot of the new year traditions in countries like england australia and the usa are actually scottish in origin 1 the phrase scottish in origin means that a the traditions first started in scotland b the traditions came to scotland from other countries 2 the writer puts inverted commas round the word traditions to show that a the word is a quotation from somewhere else b the customs don t really come from the countries mentioned');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 7, '3 ‘These include joining hands and singing.’ The phrase joining hands means:
 A putting your hands together.
 B holding the hands of other people.
4 ‘Although modern technology now makes it possible to know this well in advance, the new moon
 should be observed with the naked eye.’
 1 The phrase well in advance means
 A a long time before.
 B making good progress.
 2 The phrase with the naked eye means
 A see something using glasses
 B see something without using a telescope
5 ‘Whatever culture you look at, there seems to be one idea that underlies many of the New Year customs.’
 1 Adding the suffix -ever to question words like what, where, when or how adds the meaning that:
 A it doesn’t matter what / where / when / how.
 B the question what / where / when / how changes with time.
 Complete the sentences with similar …ever words.
 a hard I tried, I couldn’t open the door.
 b You can visit me you want to. I’m free all week.
 c I take this book with me I go.
 d You should try your best, you do in your life.
 2 Adding the prefix under- can add either of these meanings: at the level below or not enough.
 Which meaning does it add in these sentences?
 a One idea underlies many New Year customs.
 b Don’t undervalue your work; it’s better than you think.
 c Many large cities have an underground railway system.
 d You can mark important points by underlining them.
 e I think I’m underpaid for all the work I do for my company.
6 What do these words, highlighted in the text, refer to?
 1 These (line 2)
 2 it (line 5)
 3 this (line 13)
 4 one (line 20)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 these include joining hands and singing the phrase joining hands means a putting your hands together b holding the hands of other people 4 although modern technology now makes it possible to know this well in advance the new moon should be observed with the naked eye 1 the phrase well in advance means a a long time before b making good progress 2 the phrase with the naked eye means a see something using glasses b see something without using a telescope 5 whatever culture you look at there seems to be one idea that underlies many of the new year customs 1 adding the suffix ever to question words like what where when or how adds the meaning that a it doesn t matter what where when how b the question what where when how changes with time complete the sentences with similar ever words a hard i tried i couldn t open the door b you can visit me you want to i m free all week c i take this book with me i go d you should try your best you do in your life 2 adding the prefix under can add either of these meanings at the level below or not enough which meaning does it add in these sentences a one idea underlies many new year customs b don t undervalue your work it s better than you think c many large cities have an underground railway system d you can mark important points by underlining them e i think i m underpaid for all the work i do for my company 6 what do these words highlighted in the text refer to 1 these line 2 2 it line 5 3 this line 13 4 one line 20');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 7, '7 What examples can you find in the text of customs that show the ideas of ‘a new beginning’
 and ‘leaving a period behind’? Can you think of any other examples?
Unit 1 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '7 what examples can you find in the text of customs that show the ideas of a new beginning and leaving a period behind can you think of any other examples unit 1 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 8, 'Period 3 / Reading and comprehension
1 Look at the dictionary entry and the quotations. resolve (verb): to make a decision
 Then discuss the questions below in pairs or small groups. resolution (noun): a decision,
 especially about the future
‘I think in terms of the day’s resolutions, not the years’.
 Henry Moore (British artist)
‘Every time you tear a page off a calendar,
 you present a new place for new ideas and progress.’
 Charles Kettering (US inventor)
1 Why do you think New Year is traditionally a time for making resolutions in many cultures?
 2 What do you think the two quotations are saying about resolutions?
 3 In 2013, a website produced a list of the most popular ‘New Year’s resolutions’ in the UK.
 1 Which resolutions do these pictures show?
 a d
b c
e
2 Look at the list of the top ten resolutions, in which the order has been changed.
 What do you think might be the correct order?
1
 Eat better
 2
 Learn a musical instrument
 3
 Stop smoking
 4
 Read more
 5
 Spend more time with friends and family
 6
 Get a better job
 7
 Learn a new language
 8
 Spend less money
 9
 Exercise more
 10
 Spend less time texting and chatting online
8 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 1 look at the dictionary entry and the quotations resolve verb to make a decision then discuss the questions below in pairs or small groups resolution noun a decision especially about the future i think in terms of the day s resolutions not the years henry moore british artist every time you tear a page off a calendar you present a new place for new ideas and progress charles kettering us inventor 1 why do you think new year is traditionally a time for making resolutions in many cultures 2 what do you think the two quotations are saying about resolutions 3 in 2013 a website produced a list of the most popular new year s resolutions in the uk 1 which resolutions do these pictures show a d b c e 2 look at the list of the top ten resolutions in which the order has been changed what do you think might be the correct order 1 eat better 2 learn a musical instrument 3 stop smoking 4 read more 5 spend more time with friends and family 6 get a better job 7 learn a new language 8 spend less money 9 exercise more 10 spend less time texting and chatting online 8 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 9, 'Period 3 / Reading and comprehension
2 Read the newspaper article to see how close your ideas were.
THE DAILY NEWS Wednesday 27 Feb 20–
It seems that people in the UK are Instead, people are resolving to spend more
 turning away from traditional New Year’s time with family and friends (sixth place),
 resolutions, like giving up smoking, in and to improve themselves by reading
 favour of more modern ones. A website has more (fourth place) or learning a language
 just published a list of the top resolutions for or musical instrument (seventh and ninth).
 this year, showing that giving up smoking Trying to find a better job just makes it into
 has dropped from first place to eighth. the top ten.
 Health-based resolutions like getting The website’s director said that people
 more exercise (second place) and eating were moving away from negative decisions
 more healthily (third place) remain popular, like stopping bad habits towards more
 but the top choice, spending less money, positive ones. ‘They want to change their
 probably says a lot about the economic lives by doing something new,’ he said, ‘and
 situation. This year’s fifth most popular there’s a definite feeling that this kind of
 resolution, wasting less time on social media resolution has a better chance of success.’
 sites like Facebook, also reflects modern
 times.
3 Match the words and phrases from the text with their meanings.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 2 read the newspaper article to see how close your ideas were the daily news wednesday 27 feb 20 it seems that people in the uk are instead people are resolving to spend more turning away from traditional new year s time with family and friends sixth place resolutions like giving up smoking in and to improve themselves by reading favour of more modern ones a website has more fourth place or learning a language just published a list of the top resolutions for or musical instrument seventh and ninth this year showing that giving up smoking trying to find a better job just makes it into has dropped from first place to eighth the top ten health based resolutions like getting the website s director said that people more exercise second place and eating were moving away from negative decisions more healthily third place remain popular like stopping bad habits towards more but the top choice spending less money positive ones they want to change their probably says a lot about the economic lives by doing something new he said and situation this year s fifth most popular there s a definite feeling that this kind of resolution wasting less time on social media resolution has a better chance of success sites like facebook also reflects modern times 3 match the words and phrases from the text with their meanings');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 9, 'WORDS AND PHRASES FROM THE TEXT MEANINGS
 1 in favour of a fell
 2 dropped b succeeds in reaching or doing
 3 reflects c preferring
 4 makes it d relates to, is connected with
4 Use the words and phrases in Activity 3 to complete the sentences, changing the form
 if necessary.
 1 During the night, the temperature sometimes by 20 degrees in desert areas.
 2 To get fit, some people stop taking lifts using the stairs.
 3 Climbing the mountain was hard, but we finally to the top.
 4 His opinions the fact that he had a difficult childhood.
5 Discuss the questions in pairs or small groups.
 1 Why do you think ‘spending less money’ has become the most popular resolution?
 2 According to the text, why do fewer people than before choose to stop smoking? Can you think of
 a reason not mentioned in the text?
 3 Of the top ten resolutions, which one would improve your life most?
 4 Are there any resolutions you might make that are not included in the list?
Unit 1 9');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'words and phrases from the text meanings 1 in favour of a fell 2 dropped b succeeds in reaching or doing 3 reflects c preferring 4 makes it d relates to is connected with 4 use the words and phrases in activity 3 to complete the sentences changing the form if necessary 1 during the night the temperature sometimes by 20 degrees in desert areas 2 to get fit some people stop taking lifts using the stairs 3 climbing the mountain was hard but we finally to the top 4 his opinions the fact that he had a difficult childhood 5 discuss the questions in pairs or small groups 1 why do you think spending less money has become the most popular resolution 2 according to the text why do fewer people than before choose to stop smoking can you think of a reason not mentioned in the text 3 of the top ten resolutions which one would improve your life most 4 are there any resolutions you might make that are not included in the list unit 1 9');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 10, 'Period 4 / Reading and comprehension
1 Read the introduction to an article about doing something new. Then complete the
 tasks below.
MODERN LIVING | LIFESTYLE
New Year, New You!
Around this time of year, lots of people make resolutions to change their lives. Of
 course, it’s natural to associate a new year with new beginnings, but doing something
 new brings benefits to your life whenever you choose to do it. In fact, New Year is possibly
 one of the worst times of the year to make life-changing decisions if you want to stick to
 them: in Europe and North America, it coincides with the middle of winter. With its long
 hours of darkness and cold wet weather, this is definitely not a season to be optimistic.
 This may well be why, as many studies have shown, most people who make New Year’s
 resolutions usually break them after five weeks.
 So, whatever time of year it is, you might decide to learn to speak Chinese, take up
 long-distance running, become a poet, or whatever. How do you make sure you don’t
 start with great enthusiasm, but then give up soon afterwards? We’re sure following the
 five steps in this article will make success a lot more likely.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 1 read the introduction to an article about doing something new then complete the tasks below modern living lifestyle new year new you around this time of year lots of people make resolutions to change their lives of course it s natural to associate a new year with new beginnings but doing something new brings benefits to your life whenever you choose to do it in fact new year is possibly one of the worst times of the year to make life changing decisions if you want to stick to them in europe and north america it coincides with the middle of winter with its long hours of darkness and cold wet weather this is definitely not a season to be optimistic this may well be why as many studies have shown most people who make new year s resolutions usually break them after five weeks so whatever time of year it is you might decide to learn to speak chinese take up long distance running become a poet or whatever how do you make sure you don t start with great enthusiasm but then give up soon afterwards we re sure following the five steps in this article will make success a lot more likely');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 10, '1 Replace the underlined parts of the sentences with words and phrases from the text.
 (The sentences are in the same order as the words and phrases in the text.)
 1 I always connect this song with the holiday we had two years ago.
 2 It’s easy to make resolutions, but harder to not change your mind about them.
 3 Unfortunately, my birthday is at the same time as the end of the holidays.
 4 When I started, I felt that everything would be fine.
 5 She wants to start a new hobby, but she isn’t sure what to choose.
 6 He’s just started playing the guitar and is full of a strong positive feeling.
 2 Answer the questions.
 1 What two things, according to the article, are wrong with the idea of ‘New Year’s resolutions’?
 2 What do you think the rest of the article is going to do?
 A explain more about the points in the first paragraph
 B give some helpful advice to readers
 C make some new points about doing new things
10 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 replace the underlined parts of the sentences with words and phrases from the text the sentences are in the same order as the words and phrases in the text 1 i always connect this song with the holiday we had two years ago 2 it s easy to make resolutions but harder to not change your mind about them 3 unfortunately my birthday is at the same time as the end of the holidays 4 when i started i felt that everything would be fine 5 she wants to start a new hobby but she isn t sure what to choose 6 he s just started playing the guitar and is full of a strong positive feeling 2 answer the questions 1 what two things according to the article are wrong with the idea of new year s resolutions 2 what do you think the rest of the article is going to do a explain more about the points in the first paragraph b give some helpful advice to readers c make some new points about doing new things 10 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 11, 'Period 4 / Reading and comprehension
2 Read the rest of the article. Then put the titles below into the correct position (1–5).
 One step at a time Enjoy yourself Think negative
 Share it Set clear goals
1
 When you’re thinking about aims, there’s one rule you should follow above all others:
 don’t be too general. Just thinking that you ‘want to be a bit healthier’ is very unlikely
 to get you anywhere. Instead, you need to express your aim as something exact and
 practical that can be measured.
2
 Don’t spend all your time worrying about how successful you’re going to be. Remember
 to enjoy the new experience for what it is. That way there’s a far better chance that you’ll
 keep going. If you’re learning something, you’ll make much better progress if you enjoy
 the learning rather than thinking about what score you might get at the end.
3
 Including other people can have various benefits. Firstly, the more people you tell
 about what you’re doing, the less likely you are to give up, simply because you don’t
 want to have to admit it to them. Secondly, if you do something with other people, it will
 be more fun (see above) and you won’t want to let them down.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 2 read the rest of the article then put the titles below into the correct position 1 5 one step at a time enjoy yourself think negative share it set clear goals 1 when you re thinking about aims there s one rule you should follow above all others don t be too general just thinking that you want to be a bit healthier is very unlikely to get you anywhere instead you need to express your aim as something exact and practical that can be measured 2 don t spend all your time worrying about how successful you re going to be remember to enjoy the new experience for what it is that way there s a far better chance that you ll keep going if you re learning something you ll make much better progress if you enjoy the learning rather than thinking about what score you might get at the end 3 including other people can have various benefits firstly the more people you tell about what you re doing the less likely you are to give up simply because you don t want to have to admit it to them secondly if you do something with other people it will be more fun see above and you won t want to let them down');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 11, '4
 Yes, you did read that correctly. Of course, the usual advice is to stay positive. But
 there will almost certainly be a time when everything seems to be going wrong and you
 start thinking it’s all too hard. Studies show that it’s better to think about what could go
 wrong so that you can have a plan in place when it happens.
5
 Don’t try to do everything at once. Divide your final aim into smaller parts so that
 getting to the end of each part is one small success, and one step nearer to the goal.
P08
3 Discuss the questions in pairs or small groups.
 1 When you decide to take up something new, are you the kind of person that sticks to it, or the kind of
 person that might give up after a time?
 2 Which of the pieces of advice in the article do you think might be helpful when learning a language?
I’d like to say I stick to resolutions, I like the idea of including other people.
 but I think I might be a bit lazy. I think that would probably help a lot.
Unit 1 11');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 yes you did read that correctly of course the usual advice is to stay positive but there will almost certainly be a time when everything seems to be going wrong and you start thinking it s all too hard studies show that it s better to think about what could go wrong so that you can have a plan in place when it happens 5 don t try to do everything at once divide your final aim into smaller parts so that getting to the end of each part is one small success and one step nearer to the goal p08 3 discuss the questions in pairs or small groups 1 when you decide to take up something new are you the kind of person that sticks to it or the kind of person that might give up after a time 2 which of the pieces of advice in the article do you think might be helpful when learning a language i d like to say i stick to resolutions i like the idea of including other people but i think i might be a bit lazy i think that would probably help a lot unit 1 11');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 12, 'Period 5 / Writing skills
1 Discuss the questions in pairs or small groups.
 An English-speaking friend wants to learn Arabic.
 1 What do you think English speakers might find 2 What is the best way to learn it?
 most difficult about Arabic? 3 What other advice would you give?
2 Read part of a letter from an English-speaking friend.
I’ve made a resolution: I’m going to learn Arabic. As you know, I can speak it a little and understand
 very basic conversations, but I can’t read or write it. So, basically, I just want to get better.
 What’s the best way to do this, and what do you think I might find difficult? I’m a bit lazy, so have you
 got any other advice that could help me to stick to it and not give up?
 Any ideas will be very welcome!
3 Write a reply to the letter, using ideas from your discussion and advice from the text
 in Period 4.
Say what you think
 Thanks for your letter. It was good to hear from you. about this decision.
 So, you’ve decided
 What was the most
 important rule in
 First, you say you ‘just want to get better’. The problem with this the Period 4 text?
 resolution is
 What would an English
 speaker find difficult?
 Anyway, the hardest part for you might be
 Give some advice about
 I think you should how to solve this difficulty.
Give some general advice
 In general,
 about learning languages.
I hope this helps. Good luck!
 In this Unit you have learnt about:
 ▶▶ New Year customs in different countries');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 writing skills 1 discuss the questions in pairs or small groups an english speaking friend wants to learn arabic 1 what do you think english speakers might find 2 what is the best way to learn it most difficult about arabic 3 what other advice would you give 2 read part of a letter from an english speaking friend i ve made a resolution i m going to learn arabic as you know i can speak it a little and understand very basic conversations but i can t read or write it so basically i just want to get better what s the best way to do this and what do you think i might find difficult i m a bit lazy so have you got any other advice that could help me to stick to it and not give up any ideas will be very welcome 3 write a reply to the letter using ideas from your discussion and advice from the text in period 4 say what you think thanks for your letter it was good to hear from you about this decision so you ve decided what was the most important rule in first you say you just want to get better the problem with this the period 4 text resolution is what would an english speaker find difficult anyway the hardest part for you might be give some advice about i think you should how to solve this difficulty give some general advice in general about learning languages i hope this helps good luck in this unit you have learnt about new year customs in different countries');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 12, '4 Think about a resolution you might make for the ▶▶ making and keeping resolutions
▶▶ dealing with unfamiliar vocabulary
 future. Then complete the plan.
 ▶▶ question words with the suffix -ever
Resolution: I want to ▶▶ words with the prefix under-
▶▶ describing people with compound
 My goal:
 adjectives like dark-haired
 Steps toward the goal:
 ▶▶ phrasal verbs with away and other particles
What could go wrong: ▶▶ compound adjectives made from nouns +
My chance of success (%): -ing forms
 ▶▶ joining information in sentences
▶▶ writing advice letters
12 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 think about a resolution you might make for the making and keeping resolutions dealing with unfamiliar vocabulary future then complete the plan question words with the suffix ever resolution i want to words with the prefix under describing people with compound my goal adjectives like dark haired steps toward the goal phrasal verbs with away and other particles what could go wrong compound adjectives made from nouns my chance of success ing forms joining information in sentences writing advice letters 12 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 14, 'Period 5 / Literature
1 Read the two sections below: About the author and About this play. Then match the dates
 in the table with what happened in that year.
DATES WHAT HAPPENED
 1 1564 a The Globe theatre in London was built.
 2 1582 b Shakespeare wrote Romeo and Juliet.
 3 1595 (?) c Shakespeare died.
 4 1598 d Shakespeare was born.
 5 1599 e Shakespeare got married.
 6 1607 (?) f Shakespeare stopped acting.
 7 1616 g The 2nd edition of Romeo and Juliet was published.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 literature 1 read the two sections below about the author and about this play then match the dates in the table with what happened in that year dates what happened 1 1564 a the globe theatre in london was built 2 1582 b shakespeare wrote romeo and juliet 3 1595 c shakespeare died 4 1598 d shakespeare was born 5 1599 e shakespeare got married 6 1607 f shakespeare stopped acting 7 1616 g the 2nd edition of romeo and juliet was published');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 14, 'About the author
 William Shakespeare is believed to be the greatest English 1
 playwright writer of
 writer of all time. He was born in Stratford-upon-Avon, in plays
 2
 performed acted in
 England, in April 1564. His father was an important man in public
 the town. In December 1582, Shakespeare married Anne
 Hathaway, the daughter of a farmer, and they had three children. We know very
 little about Shakespeare’s early life. Some people believe that he worked as a
 teacher. Other people think that he became a member of a travelling group of
 actors. But we do know that by 1592, Shakespeare was living in London. By then,
 he had already become quite well known as an actor and a playwright1.
 At that time, in the early 1590s, the first theatres were just opening in England. In 1594, Shakespeare joined a
 new group of actors, and they became very successful. In 1598, they built their own theatre, The Globe, which was
 unusual because it had a round shape. Theatres at that time were very different to modern theatres. There was very
 little scenery and no curtain, and there were no breaks between scenes, so watching a play was a very different
 experience from today. Women were not allowed to act, so female characters were acted by boys. Most of the
 theatres did not have roofs, so plays were only shown in good weather and in daylight. Rich, educated people sat in
 the high parts of the theatre, and poorer people stood in the area in front of the stage. It was important that a lot of
 people enjoyed the plays because writing and acting plays was a business and needed to make money. This is why
 the plays mix together poetry and simple jokes.
 In about 1607, Shakespeare stopped acting. After that time, he
 lived mostly in Stratford. He had become quite rich, and was a very
 important person in Stratford. He died there on his birthday,
 in 1616. During his life, Shakespeare wrote about 37 plays
 and many poems. Many of his plays were only published as
 books after his death. In Shakespeare’s time, people used
 to write plays very quickly. The actors performed them a
 few times, and then they threw them away. No one really
 thought of keeping plays for people to read. Because of this,
 the plays of Shakespeare that we read today are probably not
 exactly the same as the ones that he first wrote. These plays are
 still performed2 all over the world today, and people in schools,
 colleges and universities have been studying his work for many years.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'about the author william shakespeare is believed to be the greatest english 1 playwright writer of writer of all time he was born in stratford upon avon in plays 2 performed acted in england in april 1564 his father was an important man in public the town in december 1582 shakespeare married anne hathaway the daughter of a farmer and they had three children we know very little about shakespeare s early life some people believe that he worked as a teacher other people think that he became a member of a travelling group of actors but we do know that by 1592 shakespeare was living in london by then he had already become quite well known as an actor and a playwright1 at that time in the early 1590s the first theatres were just opening in england in 1594 shakespeare joined a new group of actors and they became very successful in 1598 they built their own theatre the globe which was unusual because it had a round shape theatres at that time were very different to modern theatres there was very little scenery and no curtain and there were no breaks between scenes so watching a play was a very different experience from today women were not allowed to act so female characters were acted by boys most of the theatres did not have roofs so plays were only shown in good weather and in daylight rich educated people sat in the high parts of the theatre and poorer people stood in the area in front of the stage it was important that a lot of people enjoyed the plays because writing and acting plays was a business and needed to make money this is why the plays mix together poetry and simple jokes in about 1607 shakespeare stopped acting after that time he lived mostly in stratford he had become quite rich and was a very important person in stratford he died there on his birthday in 1616 during his life shakespeare wrote about 37 plays and many poems many of his plays were only published as books after his death in shakespeare s time people used to write plays very quickly the actors performed them a few times and then they threw them away no one really thought of keeping plays for people to read because of this the plays of shakespeare that we read today are probably not exactly the same as the ones that he first wrote these plays are still performed2 all over the world today and people in schools colleges and universities have been studying his work for many years');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 15, 'About this play
Romeo and Juliet is a very famous play about two young people who fall in love with each other. They both come
from very important and rich families in the Italian city of Verona, where most of the story happens. However, their
families, the Montagues and the Capulets, had an argument many years before. The play is about how Romeo and Juliet
continue to love each other although their families are enemies.
 Shakespeare wrote many tragedies (sad plays in which people die), and Romeo and Juliet is one of these. The play
is about the difficulty of being idealistic (believing in something which is good, but very difficult to make happen) in
the real world. The love between Romeo and Juliet is very strong, but it is also impossible because of the argument
between their families. The play is very famous because it has such an interesting but sad story, and such beautiful
love poetry.
 Romeo and Juliet was probably written and performed for the first time in 1595. We cannot be sure of the exact year.
The story of the lovers was already quite well known in England before Shakespeare wrote his play because there were
several other plays about Romeo and Juliet at that time, and a poem called The Tragical Historie of Romeo and Juliet.
Shakespeare followed this poem closely when he wrote his play, using the story and many of the characters. Some of
the lines and speeches are even very like ones from the poem.
 Shakespeare’s Romeo and Juliet was first published3 in 1597, but this edition4 of the play 3
 published printed as
was not actually written by Shakespeare. It was probably put together from the actors’ lines, a book');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'about this play romeo and juliet is a very famous play about two young people who fall in love with each other they both come from very important and rich families in the italian city of verona where most of the story happens however their families the montagues and the capulets had an argument many years before the play is about how romeo and juliet continue to love each other although their families are enemies shakespeare wrote many tragedies sad plays in which people die and romeo and juliet is one of these the play is about the difficulty of being idealistic believing in something which is good but very difficult to make happen in the real world the love between romeo and juliet is very strong but it is also impossible because of the argument between their families the play is very famous because it has such an interesting but sad story and such beautiful love poetry romeo and juliet was probably written and performed for the first time in 1595 we cannot be sure of the exact year the story of the lovers was already quite well known in england before shakespeare wrote his play because there were several other plays about romeo and juliet at that time and a poem called the tragical historie of romeo and juliet shakespeare followed this poem closely when he wrote his play using the story and many of the characters some of the lines and speeches are even very like ones from the poem shakespeare s romeo and juliet was first published3 in 1597 but this edition4 of the play 3 published printed as was not actually written by shakespeare it was probably put together from the actors lines a book');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 15, 'and from what people wrote down or remembered about the play. The second edition of the
 4
 edition single printing
play, published in 1599, was actually written by Shakespeare.
People in the story
The Capulet family The Montague family Other characters
Lord and Lady Capulet Lord and Lady Montague Nurse, who looks after Juliet Balthasar, Romeo’s servant
Juliet, their daughter Romeo, their son Paris, who wants to marry Juliet Mercutio, Romeo’s friend
Tybalt, Juliet’s cousin Benvolio, Romeo’s cousin Friar Laurence, a religious man Prince Escalus, the ruler of Verona
2 Answer the questions.
 1 Why do people disagree about what Shakespeare did before he moved to London?
 2 What was strange about The Globe theatre?
 3 In what ways were theatres and plays in Shakespeare’s time different from modern ones? (There are
 four ways.)
 4 Why couldn’t people read Shakespeare’s plays while he was alive?
 5 Why are the Capulet and Montague families enemies?
 6 Where did Shakespeare get the story of Romeo and Juliet from?
 7 Why is the second edition of Romeo and Juliet more important than the first?
3 Read Extract 1 on pages 46–47. Then complete the table.
PEOPLE TRYING TO JOIN IN THE FIGHTING PEOPLE TRYING TO STOP THE FIGHTING
Tybalt Benvolio
Unit 1 15');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'and from what people wrote down or remembered about the play the second edition of the 4 edition single printing play published in 1599 was actually written by shakespeare people in the story the capulet family the montague family other characters lord and lady capulet lord and lady montague nurse who looks after juliet balthasar romeo s servant juliet their daughter romeo their son paris who wants to marry juliet mercutio romeo s friend tybalt juliet s cousin benvolio romeo s cousin friar laurence a religious man prince escalus the ruler of verona 2 answer the questions 1 why do people disagree about what shakespeare did before he moved to london 2 what was strange about the globe theatre 3 in what ways were theatres and plays in shakespeare s time different from modern ones there are four ways 4 why couldn t people read shakespeare s plays while he was alive 5 why are the capulet and montague families enemies 6 where did shakespeare get the story of romeo and juliet from 7 why is the second edition of romeo and juliet more important than the first 3 read extract 1 on pages 46 47 then complete the table people trying to join in the fighting people trying to stop the fighting tybalt benvolio unit 1 15');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 16, 'A
LITERATURE
ROMEO AND JULIET
 1
 stabs attacks with a knife or sword Extract 1 (Act 1, Scene 1)
 [Verona, Italy. Servants of the Montague and Capulet families are fighting
 in the street. Benvolio, holding his sword, is trying to stop them fighting.
 Enter Tybalt]
 Tybalt: So you’re fighting with the servants now, are you, Benvolio? [Pulls
 his sword out] Come and fight with me, and let me kill you!
 Benvolio: I don’t want to fight with you. I am just trying to stop these men
 fighting. Put your sword away! Or use it to help me keep the peace.
 Tybalt: How can you talk about peace when you are holding your sword?
 Peace! I hate that word. I hate it as much as I hate all the Montagues –
 and you! [Stabs1 at Benvolio with his sword] Here, take that!
 [Some old men from the town arrive with their swords to try and stop the
 fighting. Enter Old Capulet and Lady Capulet, wearing their night clothes]
16 Romeo and Juliet');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'a literature romeo and juliet 1 stabs attacks with a knife or sword extract 1 act 1 scene 1 verona italy servants of the montague and capulet families are fighting in the street benvolio holding his sword is trying to stop them fighting enter tybalt tybalt so you re fighting with the servants now are you benvolio pulls his sword out come and fight with me and let me kill you benvolio i don t want to fight with you i am just trying to stop these men fighting put your sword away or use it to help me keep the peace tybalt how can you talk about peace when you are holding your sword peace i hate that word i hate it as much as i hate all the montagues and you stabs1 at benvolio with his sword here take that some old men from the town arrive with their swords to try and stop the fighting enter old capulet and lady capulet wearing their night clothes 16 romeo and juliet');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 17, 'Capulet: What’s all this noise about? [Sees Tybalt and Benvolio fighting and 2
 villain bad person, person of no value
 stands forward] [to his servants] Bring me my sword!
Lady Capulet: [Holding him back] No! You are too old to fight!
Capulet: [Pulls himself away from Lady Capulet] There’s old Montague! He
 is holding his sword. Why should I stand back when he is ready to fight?
 [to his servants] Bring me my sword, I said!
[Enter Old Montague and Lady Montague]
Montague: You villain2, Capulet! [to his wife, who is trying to hold him back]
 Don’t hold on to me! Let me go!
Lady Montague: No! You’ll stay right here!
[Enter Prince Escalus]
Prince Escalus: [Shouting above the noise of the fighting] Listen to me, you
 enemies of the peace! What a terrible thing to fight with your neighbours!
 [No one hears the Prince and the fighting continues] You there! [Shouting
 more loudly] You men, you animals! Can you only put out the fire of your
 anger with blood? Put your swords down, and listen to your angry
 prince, or I will punish you all. [The men finally hear the Prince and stop
 fighting. The Prince turns angrily to Capulet and Montague] This is the
 third time that people have fought in the streets because of your silly
 arguments. You have broken the peace of our town three times. [Points
 to the old men from the town] Look at these people! They are old men.
 They haven’t picked up their swords for years, and now they have had to
 use them again to stop you fighting! If you ever cause trouble in our
 town again, I will punish you by death. Capulet, come with me now.
 Montague, come and see me this afternoon. Everyone else can go.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'capulet what s all this noise about sees tybalt and benvolio fighting and 2 villain bad person person of no value stands forward to his servants bring me my sword lady capulet holding him back no you are too old to fight capulet pulls himself away from lady capulet there s old montague he is holding his sword why should i stand back when he is ready to fight to his servants bring me my sword i said enter old montague and lady montague montague you villain2 capulet to his wife who is trying to hold him back don t hold on to me let me go lady montague no you ll stay right here enter prince escalus prince escalus shouting above the noise of the fighting listen to me you enemies of the peace what a terrible thing to fight with your neighbours no one hears the prince and the fighting continues you there shouting more loudly you men you animals can you only put out the fire of your anger with blood put your swords down and listen to your angry prince or i will punish you all the men finally hear the prince and stop fighting the prince turns angrily to capulet and montague this is the third time that people have fought in the streets because of your silly arguments you have broken the peace of our town three times points to the old men from the town look at these people they are old men they haven t picked up their swords for years and now they have had to use them again to stop you fighting if you ever cause trouble in our town again i will punish you by death capulet come with me now montague come and see me this afternoon everyone else can go');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 17, 'Extract 2 (Act 1, Scene 4)
Romeo: [to himself] I have a terrible feeling that something will happen
 tonight. Something will begin at this party, and it will bring my useless
 life to an early death. But there is nothing I can do about it. [Turns to his
 friends] Come on, then, gentlemen.
[They walk around the stage]
[Enter Capulet, Lady Capulet, Juliet, Tybalt and Nurse with all the guests.
They welcome Romeo and his friends, who are all wearing masks]
Capulet: Welcome, gentlemen. I’m sure the ladies will all want to dance
 with you. Oh, I remember the days when I wore a mask to parties
 and could whisper things in a pretty lady’s ear. But not anymore. Not
 anymore! Anyway, you are welcome, gentlemen. Let’s have music! Clear
 the floor! And dance, girls!
[Music plays and they dance]
Romeo and Juliet 17');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'extract 2 act 1 scene 4 romeo to himself i have a terrible feeling that something will happen tonight something will begin at this party and it will bring my useless life to an early death but there is nothing i can do about it turns to his friends come on then gentlemen they walk around the stage enter capulet lady capulet juliet tybalt and nurse with all the guests they welcome romeo and his friends who are all wearing masks capulet welcome gentlemen i m sure the ladies will all want to dance with you oh i remember the days when i wore a mask to parties and could whisper things in a pretty lady s ear but not anymore not anymore anyway you are welcome gentlemen let s have music clear the floor and dance girls music plays and they dance romeo and juliet 17');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 18, '3
 torches fires used to light a room Romeo: [to a servant, pointing at Juliet] Who is that lady dancing with the
 4
 jewel valuable stone, like a diamond man over there?
 5
 precious very valuable
 Servant: I don’t know, sir.
 6
 crows black birds
 7
 scorn make fun of Romeo: [to himself] Oh, she could teach the torches3 how to burn brightly.
 She shines like a jewel4 in the night – her beauty is too precious5 for this
 earth. Next to the other women, she looks like a snowy dove in a group
 of crows6. When the dance is over, I shall watch where she stands … Did
 I think that I was in love before? Forget about that! For I am seeing true
 beauty for the first time now.
 Tybalt: [Hearing Romeo’s voice] This man sounds like a Montague. [to his
 servant boy] Bring me my sword, boy. [Exit servant boy] [Angrily] How
 dare he come here, wearing a mask, to scorn7 our celebrations? I will kill
 him for this!
 Capulet: [Hearing Tybalt] What’s the matter, Tybalt? What are you so angry
 about?
 Tybalt: [Pointing at Romeo] Uncle, that man is a Montague, our enemy. The
 villain has come here to scorn our celebrations.
 Capulet: [Looking at Romeo in his mask and suddenly recognising him] Oh,
 it’s young Romeo, is it?
 Tybalt: Yes, it’s that villain Romeo!
 Capulet: Calm down, Tybalt. Leave him alone. He seems like a very polite
 gentleman. In fact, I have heard from other people that he is a good
 young man, and very well behaved. I would never be rude to him in my
 own house. So leave him alone. Do what I say. Don’t look so angry.
 Tybalt: It is the only way to look when one of the guests is a villain! I won’t
 allow it.
 Capulet: [Whispering angrily] Whose house is this, mine or yours? Do what
 I say! ‘I won’t allow it!’ Who do you think you are? You’re going to start a
 fight among my guests, are you? You’re going to tell everyone what to do?
 Tybalt: We should do something, Uncle.
 Capulet: Oh, should we? You are a childish boy! You want to go against me,
 do you! You are a very rude young man. Now go quietly and be polite.
 [Loudly, to the dancers, as the dance finishes] Very good, my friends!
 Tybalt: I shall leave Romeo alone. But I am afraid that there will be terrible
 problems because he has come here tonight. [Exit Tybalt]
 Romeo: [Standing next to Juliet, taking her hand, and whispering quietly
 in her ear] I know I should not touch your hand. It is too perfect for my
 rough touch.
 Juliet: Good sir, you are unkind to your hand.
 [Nurse comes up to Juliet]');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 torches fires used to light a room romeo to a servant pointing at juliet who is that lady dancing with the 4 jewel valuable stone like a diamond man over there 5 precious very valuable servant i don t know sir 6 crows black birds 7 scorn make fun of romeo to himself oh she could teach the torches3 how to burn brightly she shines like a jewel4 in the night her beauty is too precious5 for this earth next to the other women she looks like a snowy dove in a group of crows6 when the dance is over i shall watch where she stands did i think that i was in love before forget about that for i am seeing true beauty for the first time now tybalt hearing romeo s voice this man sounds like a montague to his servant boy bring me my sword boy exit servant boy angrily how dare he come here wearing a mask to scorn7 our celebrations i will kill him for this capulet hearing tybalt what s the matter tybalt what are you so angry about tybalt pointing at romeo uncle that man is a montague our enemy the villain has come here to scorn our celebrations capulet looking at romeo in his mask and suddenly recognising him oh it s young romeo is it tybalt yes it s that villain romeo capulet calm down tybalt leave him alone he seems like a very polite gentleman in fact i have heard from other people that he is a good young man and very well behaved i would never be rude to him in my own house so leave him alone do what i say don t look so angry tybalt it is the only way to look when one of the guests is a villain i won t allow it capulet whispering angrily whose house is this mine or yours do what i say i won t allow it who do you think you are you re going to start a fight among my guests are you you re going to tell everyone what to do tybalt we should do something uncle capulet oh should we you are a childish boy you want to go against me do you you are a very rude young man now go quietly and be polite loudly to the dancers as the dance finishes very good my friends tybalt i shall leave romeo alone but i am afraid that there will be terrible problems because he has come here tonight exit tybalt romeo standing next to juliet taking her hand and whispering quietly in her ear i know i should not touch your hand it is too perfect for my rough touch juliet good sir you are unkind to your hand nurse comes up to juliet');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 19, 'Literature
Nurse: Madam, your mother wants to speak to you.
[Juliet moves away towards her mother]
Romeo: [to Nurse] Who is her mother?
Nurse: Her mother, young man, is the lady of the house. She’s a good lady.
 And I am Nurse to her daughter – the young lady that you were talking
 to just now. [Smiles at Romeo and whispers in his ear] I tell you, the man
 who wins her love will have plenty of money!
Romeo: [Turning away, shocked] She is a Capulet! Now my life is in the
 hands of my enemy!
Benvolio: [Coming up to Romeo] Let’s go. The party is over.
Capulet: [Sees Benvolio and Romeo getting ready to go] Thank you for coming
 and good night, gentlemen. [to Lady Capulet and the other guests] Come
 on, then, let’s all go to bed. It’s very late. I must go and get some sleep.
[Exit Capulet, Lady Capulet, Romeo and his friends and the other guests]
Juliet: Come here, Nurse. [Watching the guests leaving and pointing at
 Romeo] Who is that gentleman – the man who wouldn’t dance?
Nurse: I don’t know.
Juliet: Go and ask his name, Nurse. [to herself] If he is married, I think I will die!
Nurse: [Coming back] His name is Romeo, and he is a Montague! He is the
 only son of your great enemy.
Juliet: The only man I have ever loved is from the only family I have ever
 hated! I fell in love with him without knowing who he is. And now it is
 too late. Oh, what a way to fall in love for the first time!');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'literature nurse madam your mother wants to speak to you juliet moves away towards her mother romeo to nurse who is her mother nurse her mother young man is the lady of the house she s a good lady and i am nurse to her daughter the young lady that you were talking to just now smiles at romeo and whispers in his ear i tell you the man who wins her love will have plenty of money romeo turning away shocked she is a capulet now my life is in the hands of my enemy benvolio coming up to romeo let s go the party is over capulet sees benvolio and romeo getting ready to go thank you for coming and good night gentlemen to lady capulet and the other guests come on then let s all go to bed it s very late i must go and get some sleep exit capulet lady capulet romeo and his friends and the other guests juliet come here nurse watching the guests leaving and pointing at romeo who is that gentleman the man who wouldn t dance nurse i don t know juliet go and ask his name nurse to herself if he is married i think i will die nurse coming back his name is romeo and he is a montague he is the only son of your great enemy juliet the only man i have ever loved is from the only family i have ever hated i fell in love with him without knowing who he is and now it is too late oh what a way to fall in love for the first time');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 19, 'Extract 3 (Act 2, Scene 1)
Juliet: [to herself] Oh Romeo, Romeo, why does your name have to be
 Romeo? Tell me that Montague is not your father, and that that is not
 your name. Or, if you won’t do that, just promise to be my love, and I
 shall no longer be a Capulet.
Romeo: [to himself] Should I say something, or should I wait?
Juliet: [to herself] It is only your name that is my enemy. If you had another
 name, you would still be the same person. A rose would still smell as
 sweet, if it were called something different. And Romeo would still be as
 perfect, even if he were not called Romeo. Give up your name, Romeo –
 it is not part of you, anyway – and take me instead.
Romeo: [to Juliet, loudly] Just call me ‘love’, and I shall never be Romeo again.
Juliet: [Shocked that someone is listening to her] Who is that, hiding in the
 night and listening to my private talk?
Romeo: I cannot tell you my name. My name is hateful to me because it is
 an enemy to you. If it were written on paper, I would tear it up.
Romeo and Juliet 19');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'extract 3 act 2 scene 1 juliet to herself oh romeo romeo why does your name have to be romeo tell me that montague is not your father and that that is not your name or if you won t do that just promise to be my love and i shall no longer be a capulet romeo to himself should i say something or should i wait juliet to herself it is only your name that is my enemy if you had another name you would still be the same person a rose would still smell as sweet if it were called something different and romeo would still be as perfect even if he were not called romeo give up your name romeo it is not part of you anyway and take me instead romeo to juliet loudly just call me love and i shall never be romeo again juliet shocked that someone is listening to her who is that hiding in the night and listening to my private talk romeo i cannot tell you my name my name is hateful to me because it is an enemy to you if it were written on paper i would tear it up romeo and juliet 19');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 20, 'Literature
8
 blush your face goes red because Juliet: You have only said a few words, but I know your voice already. Aren’t
 you are embarrassed you Romeo, and a Montague?
 9
 frown put on a serious face
 Romeo: I am neither, fair lady, if you dislike either of them.
 Juliet: How did you get here, and why did you come? The walls are high
 and difficult to climb. And if my family find you here, they will kill you.
 Romeo: Love’s light wings helped me to fly over the walls. Stone walls
 cannot keep love out. Love is brave enough to try anything – so your
 family will not stop me.
 Juliet: The mask of night is covering my face tonight. If it were not, you
 would see me blush8 about the things that you heard me say. I should
 say that they are not true, I know. But for once, I’m not going to worry
 about behaving properly. Do you love me? Oh, gentle Romeo, if you
 do, tell me honestly. If you think I have been won too easily, I’ll frown9
 and say no, and you can try to win my love. But otherwise I am not
 going to pretend. Believe me, other women may be better at hiding
20 Romeo and Juliet');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'literature 8 blush your face goes red because juliet you have only said a few words but i know your voice already aren t you are embarrassed you romeo and a montague 9 frown put on a serious face romeo i am neither fair lady if you dislike either of them juliet how did you get here and why did you come the walls are high and difficult to climb and if my family find you here they will kill you romeo love s light wings helped me to fly over the walls stone walls cannot keep love out love is brave enough to try anything so your family will not stop me juliet the mask of night is covering my face tonight if it were not you would see me blush8 about the things that you heard me say i should say that they are not true i know but for once i m not going to worry about behaving properly do you love me oh gentle romeo if you do tell me honestly if you think i have been won too easily i ll frown9 and say no and you can try to win my love but otherwise i am not going to pretend believe me other women may be better at hiding 20 romeo and juliet');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 21, 'Literature
their feelings, but I shall be more true than they could ever be. Don’t 10
 swear make a serious promise
 think that I have given in to you so quickly because my love for you (usually in the name of God)
is light.
 11
 bud a young flower before it opens
 12
 faithful vow honest promise
Romeo: Lady, I swear10 to you by the moon, which lights up the tops of these 13
 messenger person who carries
 fruit-trees … information from one person to another');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'literature their feelings but i shall be more true than they could ever be don t 10 swear make a serious promise think that i have given in to you so quickly because my love for you usually in the name of god is light 11 bud a young flower before it opens 12 faithful vow honest promise romeo lady i swear10 to you by the moon which lights up the tops of these 13 messenger person who carries fruit trees information from one person to another');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 21, 'Juliet: Oh, don’t swear by the moon, which changes all through the
 month. I don’t want your love to be changeable like the moon. If you
 must swear, swear by yourself. For you are the god that I love. And I’ll
 believe you.
Romeo: If my sweet love …
Juliet: [Interrupting him] No, do not swear! Although I love you, this is too
 sudden. It is too much like lightning, which is gone before you notice it.
 Sweet, good night. This bud11 of love may have grown into a beautiful
 flower when we next meet. Good night, good night. Sleep as sweetly as
 I will.
Romeo: Don’t go like this! Let us make a faithful vow12 of love to each other.
Juliet: I had already given you my vow, even before you asked for it.
 [Looks back in through her window] I hear some noise inside. Dear love,
 goodbye.
[Nurse calls inside]
 [Calling to Nurse] I’m coming, good Nurse! [to Romeo] Sweet Montague,
 be true. Stay there, I’ll come back in a moment. [Exit Juliet]
Romeo: Oh wonderful, wonderful night! I am afraid that this is all a dream.
 It is too perfect to be true.
[Enter Juliet above]
Juliet: I shall just say one thing, dear Romeo, and then we must say good
 night. If you are honourable with your love, and want to marry me, I will
 send a messenger13 to you tomorrow. Tell the messenger when and
 where we shall be married. And I shall come to you. I will give you my
 life, and follow you throughout the world.
Romeo and Juliet 21');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'juliet oh don t swear by the moon which changes all through the month i don t want your love to be changeable like the moon if you must swear swear by yourself for you are the god that i love and i ll believe you romeo if my sweet love juliet interrupting him no do not swear although i love you this is too sudden it is too much like lightning which is gone before you notice it sweet good night this bud11 of love may have grown into a beautiful flower when we next meet good night good night sleep as sweetly as i will romeo don t go like this let us make a faithful vow12 of love to each other juliet i had already given you my vow even before you asked for it looks back in through her window i hear some noise inside dear love goodbye nurse calls inside calling to nurse i m coming good nurse to romeo sweet montague be true stay there i ll come back in a moment exit juliet romeo oh wonderful wonderful night i am afraid that this is all a dream it is too perfect to be true enter juliet above juliet i shall just say one thing dear romeo and then we must say good night if you are honourable with your love and want to marry me i will send a messenger13 to you tomorrow tell the messenger when and where we shall be married and i shall come to you i will give you my life and follow you throughout the world romeo and juliet 21');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 22, 'PROGRESS TEST 1 (UNITS 1–3) Progress test 1 Period 1
Reading 1
 1 Read the text about film industries around the world. Match the titles with the correct
 paragraphs. (There is one more title than you need.)
 A An important provider of jobs paragraph
 B A common idea, but wrong paragraph
 C National industries encouraged by law paragraph
 D Small but strong paragraph
 E Why Hollywood is so successful paragraph
 F Much more than the rest paragraph');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 units 1 3 progress test 1 period 1 reading 1 1 read the text about film industries around the world match the titles with the correct paragraphs there is one more title than you need a an important provider of jobs paragraph b a common idea but wrong paragraph c national industries encouraged by law paragraph d small but strong paragraph e why hollywood is so successful paragraph f much more than the rest paragraph');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 22, '1 What is the world’s biggest film industry? Most people would probably guess that it’s the United States,
 particularly Hollywood. Globalisation, the argument goes, has allowed the large American film companies,
 with the vast amounts of money they have available, to spread all over the world, killing off local film
 industries. In fact, film industries around the world are far from dead or dying, and the real picture is quite
 different.
 2 The answer to the question depends partly on how you define the term ‘biggest film industry’, but of the
 several answers available, some would surprise a lot of people. In terms of the number of films being made,
 there is unquestionably one clear winner: in 2011, India created over 1,000 feature films and 1,500 short
 films, a far greater number than any other country. Most people have heard of Bollywood, the name made
 up because the centre of film production was Bombay (now called Mumbai), but in fact the industry covers
 nine different regions producing their own films in sixteen different languages.
 3 The country that makes the second highest number of films is not America but Nigeria in West Africa, which
 produces nearly 50 films every week. Nigerian films have been made since the 1960s, but the growth of cheaper
 digital technology has transformed it into the second biggest employer in the country after the government.
 4 If the question is judged in terms of the amount of money made, however, the USA does come out on top,
 followed by China, which overtook Japan in 2013. One reason is of course the huge audience, plus the fact
 that the Chinese government has put a limit of 20 per year on the number of new foreign films that can be
 shown. The Korean government has a similar approach, ordering that at least 40% of films shown have to be
 Korean-made.
 5 Local film industries, in fact, are growing all over the world, from Iran to South America and from Palestine
 to Vietnam. They may not be as large as, say, Nigeria, but the same cheaper film-making technology
 now available makes it possible for them to keep going and do well. It seems that many people have
 underestimated the power of local film industries to fight back against the globalisation of film entertainment.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 what is the world s biggest film industry most people would probably guess that it s the united states particularly hollywood globalisation the argument goes has allowed the large american film companies with the vast amounts of money they have available to spread all over the world killing off local film industries in fact film industries around the world are far from dead or dying and the real picture is quite different 2 the answer to the question depends partly on how you define the term biggest film industry but of the several answers available some would surprise a lot of people in terms of the number of films being made there is unquestionably one clear winner in 2011 india created over 1 000 feature films and 1 500 short films a far greater number than any other country most people have heard of bollywood the name made up because the centre of film production was bombay now called mumbai but in fact the industry covers nine different regions producing their own films in sixteen different languages 3 the country that makes the second highest number of films is not america but nigeria in west africa which produces nearly 50 films every week nigerian films have been made since the 1960s but the growth of cheaper digital technology has transformed it into the second biggest employer in the country after the government 4 if the question is judged in terms of the amount of money made however the usa does come out on top followed by china which overtook japan in 2013 one reason is of course the huge audience plus the fact that the chinese government has put a limit of 20 per year on the number of new foreign films that can be shown the korean government has a similar approach ordering that at least 40 of films shown have to be korean made 5 local film industries in fact are growing all over the world from iran to south america and from palestine to vietnam they may not be as large as say nigeria but the same cheaper film making technology now available makes it possible for them to keep going and do well it seems that many people have underestimated the power of local film industries to fight back against the globalisation of film entertainment');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 22, '2 Decide whether the statements are TRUE or FALSE.
 1 It is easy to say which country has the biggest film industry. TRUE FALSE
 2 Film production in India is spread around the country. TRUE FALSE
 3 Until quite recently, the Japanese film industry was the second
 most profitable in the world. TRUE FALSE
 4 Films are more expensive to make than they used to be. TRUE FALSE
 5 Many countries in the world have successful film industries. TRUE FALSE
22');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 decide whether the statements are true or false 1 it is easy to say which country has the biggest film industry true false 2 film production in india is spread around the country true false 3 until quite recently the japanese film industry was the second most profitable in the world true false 4 films are more expensive to make than they used to be true false 5 many countries in the world have successful film industries true false 22');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 23, 'Progress test 1 Period 1
3 Choose the correct meaning of the underlined words and phrases. Circle A or B.
 1 ‘… killing off local film industries. In fact, film industries around the world …’
 A The sentence before was correct, but the following idea is more realistic.
 B The idea in the sentence before is wrong. The following is correct.
 2 ‘… film industries around the world are far from dead or dying …’
 A not at all    B a long distance
 3 ‘… the growth of cheaper digital technology has transformed it into the second biggest employer …’
 A moved it to    B made it
 4 ‘If the question is judged in terms of the amount of money made, however, the USA does come out on
 top.’ The question the writer is referring to is:
 A Which country produces the most films?    B Which country has the biggest film industry?
 5 Many people have underestimated the power of local film industries.
 A guessed too low    B understood
 15 marks
Reading 2
1 Read the text. Then choose the best way to continue the sentences on page 54. Circle A or B.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 1 3 choose the correct meaning of the underlined words and phrases circle a or b 1 killing off local film industries in fact film industries around the world a the sentence before was correct but the following idea is more realistic b the idea in the sentence before is wrong the following is correct 2 film industries around the world are far from dead or dying a not at all b a long distance 3 the growth of cheaper digital technology has transformed it into the second biggest employer a moved it to b made it 4 if the question is judged in terms of the amount of money made however the usa does come out on top the question the writer is referring to is a which country produces the most films b which country has the biggest film industry 5 many people have underestimated the power of local film industries a guessed too low b understood 15 marks reading 2 1 read the text then choose the best way to continue the sentences on page 54 circle a or b');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 23, 'Listening to music from cultures that aren’t your own is not, of course, new, or even recent. In fact, for as long
 as anyone can remember, local or national music styles have been changing as a result of contact with other
 cultures. You only need to think about the lute, an instrument that over 500 years ago was the most popular one
 in Europe, and is still widely played today in many different types of music. It is clear that the name is related to
 5 the Arabic al oud and that it came to Europe from the Middle East, along with the way of playing it. This is just
 one example from many of the musical mixing that has continued for centuries.
It wasn’t until the 1980s, though, that the term ‘world music’ began to be used regularly. This is not surprising,
 as this was when advances in communications technology were helping culture in general to become more
 and more globalised. The title was made popular by a group of music industry professionals in England who
 10 shared an enthusiasm for folk or traditional music from around the world. Their aim at first was to find a way of
marketing this music to audiences in Europe and North America, as one of them, Jan Iverson, explained later:
 ‘Music shops at the time either didn’t sell music from other countries, or if they did, they didn’t know where to
 put it. We literally gave them a label to put it under.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'listening to music from cultures that aren t your own is not of course new or even recent in fact for as long as anyone can remember local or national music styles have been changing as a result of contact with other cultures you only need to think about the lute an instrument that over 500 years ago was the most popular one in europe and is still widely played today in many different types of music it is clear that the name is related to 5 the arabic al oud and that it came to europe from the middle east along with the way of playing it this is just one example from many of the musical mixing that has continued for centuries it wasn t until the 1980s though that the term world music began to be used regularly this is not surprising as this was when advances in communications technology were helping culture in general to become more and more globalised the title was made popular by a group of music industry professionals in england who 10 shared an enthusiasm for folk or traditional music from around the world their aim at first was to find a way of marketing this music to audiences in europe and north america as one of them jan iverson explained later music shops at the time either didn t sell music from other countries or if they did they didn t know where to put it we literally gave them a label to put it under');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 23, 'Almost immediately, there were arguments about what the title meant. Defining it as music from anywhere in
 15 the world was clearly meaningless, so to some it came to mean traditional music from areas outside Europe and
 the USA. Others thought this was too limited because it didn’t include modern or popular music from these
 areas. There were also those who argued that the title itself had negative connotations, and that the whole
 movement was an excuse for rich countries to ‘steal’ the culture of others. But, according to Iverson, none of this
 matters: ‘None of us had any intention of stealing anything. The popularity of world music, whatever it is and
 20 whatever you want to call it, meant that audiences had a chance to listen to exciting things they hadn’t heard
before. And it gave the musicians a chance to play to big audiences around the world and make more money
 than they could ever have done if they’d stayed at home. So everyone was a winner.’
23');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'almost immediately there were arguments about what the title meant defining it as music from anywhere in 15 the world was clearly meaningless so to some it came to mean traditional music from areas outside europe and the usa others thought this was too limited because it didn t include modern or popular music from these areas there were also those who argued that the title itself had negative connotations and that the whole movement was an excuse for rich countries to steal the culture of others but according to iverson none of this matters none of us had any intention of stealing anything the popularity of world music whatever it is and 20 whatever you want to call it meant that audiences had a chance to listen to exciting things they hadn t heard before and it gave the musicians a chance to play to big audiences around the world and make more money than they could ever have done if they d stayed at home so everyone was a winner 23');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 24, 'Progress test 1 Period 1
1 The mixing of musical styles
 A is quite a recent idea for most people.
 B has been happening for many centuries.
 C began when the lute became a popular instrument.
 2 At first, using the title ‘world music’ was intended to be
 A a way of getting people to hear the music.
 B a definition of a particular musical style.
 C a business idea to make money.
 3 According to the writer, the term ‘world music’
 A obviously has very little meaning.
 B is defined differently by different people.
 C refers mainly to traditional or folk music.
 4 Jan Iverson thinks that the popularity of world music has
 A made most traditional musicians richer.
 B benefited both listeners and musicians.
 C shown the advantages of globalisation.
2 What do these words, highlighted in the text, refer to?
 1 one (line 3)
 2 them (line 11)
 3 they (line 22)
3 Complete the sentences with words or phrases from the text.
 1 The lute is an instrument whose name is an Arabic word.
 2 World music was just part of the increasingly culture in the 1980s.
 3 Some people didn’t like the of the term ‘world music’.
 10 marks
Vocabulary
 1 Complete the sentences with the words in the box.
 process underestimate implication symbol individual
 gratitude raw linked coincide favour');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 1 1 the mixing of musical styles a is quite a recent idea for most people b has been happening for many centuries c began when the lute became a popular instrument 2 at first using the title world music was intended to be a a way of getting people to hear the music b a definition of a particular musical style c a business idea to make money 3 according to the writer the term world music a obviously has very little meaning b is defined differently by different people c refers mainly to traditional or folk music 4 jan iverson thinks that the popularity of world music has a made most traditional musicians richer b benefited both listeners and musicians c shown the advantages of globalisation 2 what do these words highlighted in the text refer to 1 one line 3 2 them line 11 3 they line 22 3 complete the sentences with words or phrases from the text 1 the lute is an instrument whose name is an arabic word 2 world music was just part of the increasingly culture in the 1980s 3 some people didn t like the of the term world music 10 marks vocabulary 1 complete the sentences with the words in the box process underestimate implication symbol individual gratitude raw linked coincide favour');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 24, '1 I am writing to express my for all the help you gave me.
 2 In my country, this bird is a of hope for the future.
 3 People are moving away from laptops in of tablets and smartphones.
 4 We planned it so that the party would with a public holiday.
 5 At first I didn’t understand the of what he was saying.
 6 Problems can happen at any stage in the production .
 7 A group has a better chance of success than one lone .
 8 It’s a poor country, but it has a lot of materials.
24');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 i am writing to express my for all the help you gave me 2 in my country this bird is a of hope for the future 3 people are moving away from laptops in of tablets and smartphones 4 we planned it so that the party would with a public holiday 5 at first i didn t understand the of what he was saying 6 problems can happen at any stage in the production 7 a group has a better chance of success than one lone 8 it s a poor country but it has a lot of materials 24');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 25, 'Progress test 1 Period 1
9 They are two separate countries, but by a shared language and culture.
 10 Our big mistake was to how good the other team really was.
2 Complete the sentences with the phrases in the box.
 cut off grow out of stick to in commemoration of coincide with
1 He wrote a poem the special occasion.
 2 It’s easy to make resolutions, but much harder to them.
 3 They were from the rest of the group by the rising river.
 4 Don’t worry about your son’s habits; he’ll soon them.
 5 The fireworks are timed to the end of the show.
 10 marks
Writing Progress test 1 Period 2
1 Write an essay.
You have recently decided to take up a new hobby or learn a new skill and you have joined a club or group of
people who are doing the same thing. Write about:
▸ why you chose your new activity
▸ what the benefits are of doing it with other people
▸ what the other people in the group are like
 10 marks
Literature
1 Answer the questions.
 1 What families do Romeo and Juliet belong to?
 2 How does the Prince say the family members will be punished if they fight in future?
 3 Where do Romeo and Juliet first meet?
 4 When Juliet says that ‘a rose would still smell as sweet, if it were called something different’, what is
 she saying about names?
2 Explain the argument between Tybalt and Lord Capulet at the party.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 1 9 they are two separate countries but by a shared language and culture 10 our big mistake was to how good the other team really was 2 complete the sentences with the phrases in the box cut off grow out of stick to in commemoration of coincide with 1 he wrote a poem the special occasion 2 it s easy to make resolutions but much harder to them 3 they were from the rest of the group by the rising river 4 don t worry about your son s habits he ll soon them 5 the fireworks are timed to the end of the show 10 marks writing progress test 1 period 2 1 write an essay you have recently decided to take up a new hobby or learn a new skill and you have joined a club or group of people who are doing the same thing write about why you chose your new activity what the benefits are of doing it with other people what the other people in the group are like 10 marks literature 1 answer the questions 1 what families do romeo and juliet belong to 2 how does the prince say the family members will be punished if they fight in future 3 where do romeo and juliet first meet 4 when juliet says that a rose would still smell as sweet if it were called something different what is she saying about names 2 explain the argument between tybalt and lord capulet at the party');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 25, '3 Complete the summary of Romeo and Juliet’s second meeting. Use one word to fill each gap.
 Romeo offers to give up his (1) because he now hates it. Juliet is worried that Romeo will
 think she has fallen in love too (2) , but says she can’t (3) her feelings like
 some other women. At the end, they (4) to get married and Juliet says she will send a
 (5) the next day to arrange the time and place.
15 marks
25');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 complete the summary of romeo and juliet s second meeting use one word to fill each gap romeo offers to give up his 1 because he now hates it juliet is worried that romeo will think she has fallen in love too 2 but says she can t 3 her feelings like some other women at the end they 4 to get married and juliet says she will send a 5 the next day to arrange the time and place 15 marks 25');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 26, '2
 UNIT
Money talks
 1 Look at the quotations. Then discuss the questions below in pairs or small groups.
1 ‘Money is the root of all evil.’ 2 ‘Money has never made man happy, nor will it.
 (well-known saying) The more of it one has, the more one wants.’
 (Benjamin Franklin, US inventor)
3 ‘Money talks.’ 4 ‘Money makes the world go round.’
 (well-known saying) (song)
1 Which of the quotations above have these meanings?
 A All bad things in the world come from money.
 B Nothing important happens without money.
 C With money you can get people to do what you want.
 2 Which pair of quotations gives a positive view of money,
 and which two are negative?
 3 How true do you think the quotations are?
2 Read the newspaper headlines. Then discuss what the stories might be about in pairs or
 small groups.
 2
 1 High bonus payments ‘necessary’,
 says bank boss
 SHARE PRICES HIT
 9-YEAR LOW
 4 S LATEST
 MINISTER WELCOME
 ST
 3 Rich–poor divide getting wider, says new report ECONOMIC FORECA
3 Read the first paragraph of one of the news stories. Then match it with its headline in
 Activity 2.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 unit money talks 1 look at the quotations then discuss the questions below in pairs or small groups 1 money is the root of all evil 2 money has never made man happy nor will it well known saying the more of it one has the more one wants benjamin franklin us inventor 3 money talks 4 money makes the world go round well known saying song 1 which of the quotations above have these meanings a all bad things in the world come from money b nothing important happens without money c with money you can get people to do what you want 2 which pair of quotations gives a positive view of money and which two are negative 3 how true do you think the quotations are 2 read the newspaper headlines then discuss what the stories might be about in pairs or small groups 2 1 high bonus payments necessary says bank boss share prices hit 9 year low 4 s latest minister welcome st 3 rich poor divide getting wider says new report economic foreca 3 read the first paragraph of one of the news stories then match it with its headline in activity 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 26, 'A In a speech yesterday, the chief of one of the country’s biggest banks said he believed
 the high bonuses paid to senior bank staff were not excessive. ‘If we want to attract
 highly experienced and qualified employees,’ he said, ‘we need to be able to offer them a
 competitive income. Otherwise, they will take their talents elsewhere.’ He added that the
 introduction of a limit on bonuses paid to top bankers would not improve the position of
 poorer people in society.
4 Replace the underlined parts of the sentences with words from the text.
 (The sentences are in the same order as the words in the text.)
 1 All the workers were given extra payments when company profits went up.
 2 I don’t mind paying a reasonable amount, but this is too much.
 3 All companies need to be able to be equal to or better than others.
 4 You’d better take your bag with you. If not, someone might take it.
 5 This is just one of her many special abilities.
 6 If customers can’t get what they want, they’ll go to another place.
26 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'a in a speech yesterday the chief of one of the country s biggest banks said he believed the high bonuses paid to senior bank staff were not excessive if we want to attract highly experienced and qualified employees he said we need to be able to offer them a competitive income otherwise they will take their talents elsewhere he added that the introduction of a limit on bonuses paid to top bankers would not improve the position of poorer people in society 4 replace the underlined parts of the sentences with words from the text the sentences are in the same order as the words in the text 1 all the workers were given extra payments when company profits went up 2 i don t mind paying a reasonable amount but this is too much 3 all companies need to be able to be equal to or better than others 4 you d better take your bag with you if not someone might take it 5 this is just one of her many special abilities 6 if customers can t get what they want they ll go to another place 26 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 27, 'Period 1 / Reading and comprehension
5 Read the first paragraphs of the other three news stories. Then match them with their
 headlines in Activity 2. Were your ideas about the stories right?
B The Finance Minister has said that the latest prediction
 for the future of the country’s economy is ‘extremely good
 news’. Reacting to the latest industrial production figures C A new study by the Foundation for
 and the forecast of 1.5% growth in the coming year, he Economic and Social Research (FESR)
 claimed that it was proof that government spending cuts has produced evidence that the gap
 were working. However, he said that more reductions were between the richest and poorest in
 still needed. society is still growing. According to the
 report, the richest 10% of the population
 now have incomes almost ten times
 D Stock markets around the world suffered serious losses higher than the poorest 10%. One of the
 yesterday, causing fears that the global economy could be report’s authors added: ‘It’s a trend that
 moving towards a new crisis. Experts said that there was no shows no sign of stopping in the near
 single reason for the fall in share prices. Rather, it seemed to future.’
 be a reaction to the economic uncertainty caused by various
 recent events.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 5 read the first paragraphs of the other three news stories then match them with their headlines in activity 2 were your ideas about the stories right b the finance minister has said that the latest prediction for the future of the country s economy is extremely good news reacting to the latest industrial production figures c a new study by the foundation for and the forecast of 1 5 growth in the coming year he economic and social research fesr claimed that it was proof that government spending cuts has produced evidence that the gap were working however he said that more reductions were between the richest and poorest in still needed society is still growing according to the report the richest 10 of the population now have incomes almost ten times d stock markets around the world suffered serious losses higher than the poorest 10 one of the yesterday causing fears that the global economy could be report s authors added it s a trend that moving towards a new crisis experts said that there was no shows no sign of stopping in the near single reason for the fall in share prices rather it seemed to future be a reaction to the economic uncertainty caused by various recent events');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 27, '6 Look at all four news stories and headlines. Then complete the tasks below.
 1 The stories and headlines use synonyms (words with similar meanings) to avoid repetition.
 Match the pairs of synonyms (1–7 with a–g).
 1 proof 5 drop a fall e chief
 2 employees 6 divide b gap f staff
 3 prediction 7 boss c evidence g reductions
 d forecast
 4 cuts 
 2 Decide whether the sentences are TRUE or FALSE. If there is not enough information to decide,
 choose DOESN’T SAY.
 1 The bank chief doesn’t care about the problems of poorer people.
 TRUE   FALSE   DOESN’T SAY
 2 The FESR believes that the gap between rich and poor has reached its widest point.
 TRUE   FALSE   DOESN’T SAY
 3 The Finance Minister said that the government’s aims hadn’t been achieved yet.
 TRUE   FALSE   DOESN’T SAY
 4 The fall in share prices was caused by lack of confidence.
 TRUE   FALSE   DOESN’T SAY
7 Discuss the questions in pairs or small groups.
 1 What effect does it have on society if there is a large gap between the rich and the poor?
 2 How might government spending cuts affect people’s daily lives?
 3 Why are falling share prices seen as dangerous for the world’s economy?
 4 Which opinion below do you agree with most? Why?
It’s not fair that top business people should If companies think they need to pay
 be paid so much extra just for doing their extra to keep good staff, it’s no business
 jobs when other people have so little. of the government to try to stop them.
Unit 2 27');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '6 look at all four news stories and headlines then complete the tasks below 1 the stories and headlines use synonyms words with similar meanings to avoid repetition match the pairs of synonyms 1 7 with a g 1 proof 5 drop a fall e chief 2 employees 6 divide b gap f staff 3 prediction 7 boss c evidence g reductions d forecast 4 cuts 2 decide whether the sentences are true or false if there is not enough information to decide choose doesn t say 1 the bank chief doesn t care about the problems of poorer people true false doesn t say 2 the fesr believes that the gap between rich and poor has reached its widest point true false doesn t say 3 the finance minister said that the government s aims hadn t been achieved yet true false doesn t say 4 the fall in share prices was caused by lack of confidence true false doesn t say 7 discuss the questions in pairs or small groups 1 what effect does it have on society if there is a large gap between the rich and the poor 2 how might government spending cuts affect people s daily lives 3 why are falling share prices seen as dangerous for the world s economy 4 which opinion below do you agree with most why it s not fair that top business people should if companies think they need to pay be paid so much extra just for doing their extra to keep good staff it s no business jobs when other people have so little of the government to try to stop them unit 2 27');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 28, 'Period 2 / Reading and comprehension
1 Look at the pictures. Then discuss the question below in pairs or small groups.
 What do you think is the connection between the five pictures?
cowrie shells coins banknotes
credit / debit cards contactless payment bracelet
2 Read the article. Then complete the tasks on page 59.
From cowries to contactless: a short history of money
 1 On its own, money has little or no meaning. It only gains meaning when a group of people all accept
 that it has a certain value when used for the exchange of goods or services. To understand this, we
 need to look at what happened before money was invented.
2 In early societies, trade was carried out by bartering: the exchange of one thing or service for another. If
 one person had a bag of salt and another was good at making shoes, they could agree to exchange the
 salt for a pair of shoes. (1)
 Firstly, they each had to want what the other person was offering, and secondly they had to agree that
 the two things were of equal value.
3 To solve this problem, people started to base their trade on items that nearly everyone wanted, like salt,
 chocolate or cows. (2)
 Cowrie shells are a well-known example of this, and a step towards what we recognise as money,
 because they are easier to carry around than cows or bags of salt.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 look at the pictures then discuss the question below in pairs or small groups what do you think is the connection between the five pictures cowrie shells coins banknotes credit debit cards contactless payment bracelet 2 read the article then complete the tasks on page 59 from cowries to contactless a short history of money 1 on its own money has little or no meaning it only gains meaning when a group of people all accept that it has a certain value when used for the exchange of goods or services to understand this we need to look at what happened before money was invented 2 in early societies trade was carried out by bartering the exchange of one thing or service for another if one person had a bag of salt and another was good at making shoes they could agree to exchange the salt for a pair of shoes 1 firstly they each had to want what the other person was offering and secondly they had to agree that the two things were of equal value 3 to solve this problem people started to base their trade on items that nearly everyone wanted like salt chocolate or cows 2 cowrie shells are a well known example of this and a step towards what we recognise as money because they are easier to carry around than cows or bags of salt');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 28, '4 The Lydians, who lived in what is now Turkey, are thought to be the first people to use coins over 2,500
 years ago, although pieces of metal had been used for centuries before. (3)
 The earliest paper money was
 probably in common use in China around the year 960.
28 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 the lydians who lived in what is now turkey are thought to be the first people to use coins over 2 500 years ago although pieces of metal had been used for centuries before 3 the earliest paper money was probably in common use in china around the year 960 28 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 29, 'Period 2 / Reading and comprehension
5 In this form, money itself doesn’t need to be made of something valuable; it is only important because
 of what it represents, or stands for. (4)
 Until quite recently, for example, the British pound (£) was based on a
 promise that the bank would exchange it for one pound in weight (lb) of silver.
6 Nowadays, methods of exchange are moving away from real coins and notes that need to be carried
 around. First, there were cheques, which have now been more or less replaced by plastic credit or debit
 cards. (5)
 One example is ‘contactless’ bracelets that you wear on your wrist and pass in front of a machine.
 Another is the growing popularity of ‘bitcoins’, a digital currency that can only be used on the Internet.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 5 in this form money itself doesn t need to be made of something valuable it is only important because of what it represents or stands for 4 until quite recently for example the british pound was based on a promise that the bank would exchange it for one pound in weight lb of silver 6 nowadays methods of exchange are moving away from real coins and notes that need to be carried around first there were cheques which have now been more or less replaced by plastic credit or debit cards 5 one example is contactless bracelets that you wear on your wrist and pass in front of a machine another is the growing popularity of bitcoins a digital currency that can only be used on the internet');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 29, '1 Five sentences have been removed from the article. Write the missing sentences in the correct blanks.
 A It didn’t have to be something that they needed, just something desirable.
 B But this only worked on two conditions.
 C More recent developments have moved even further in this direction.
 D This is why it is known as representative money.
 E Other countries soon followed, making their own coins with agreed values.
2 Choose the best title for each paragraph.
 A No value in the materials paragraph
 B The beginning of money as we know it    paragraph
 C Towards unreality paragraph
 D What is money? paragraph
 E Different examples of ‘money’ paragraph
 F Before money paragraph
3 Choose the best way to continue the sentences. Circle A, B or C.
 1 Bartering is described as
 A the earliest form of money.
 B only used by particular societies.
 C a trading system with certain problems.
 2 Salt could be used as currency because
 A it was something most people wanted.
 B it could be found almost anywhere.
 C it was easy for people to carry around.
 3 The main point that the text makes about paper money is that
 A it was first made in China.
 B it has no value as a material.
 C it is difficult to copy exactly.
 4 The text suggests that the history of money is
 A an important subject for economists.
 B a series of steps that move away from real life.
 C the story of the development of early human societies.
4 Discuss the questions in pairs or small groups. What type of money do you use most often? Why?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 five sentences have been removed from the article write the missing sentences in the correct blanks a it didn t have to be something that they needed just something desirable b but this only worked on two conditions c more recent developments have moved even further in this direction d this is why it is known as representative money e other countries soon followed making their own coins with agreed values 2 choose the best title for each paragraph a no value in the materials paragraph b the beginning of money as we know it paragraph c towards unreality paragraph d what is money paragraph e different examples of money paragraph f before money paragraph 3 choose the best way to continue the sentences circle a b or c 1 bartering is described as a the earliest form of money b only used by particular societies c a trading system with certain problems 2 salt could be used as currency because a it was something most people wanted b it could be found almost anywhere c it was easy for people to carry around 3 the main point that the text makes about paper money is that a it was first made in china b it has no value as a material c it is difficult to copy exactly 4 the text suggests that the history of money is a an important subject for economists b a series of steps that move away from real life c the story of the development of early human societies 4 discuss the questions in pairs or small groups what type of money do you use most often why');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 29, 'I’ve got a card, but I don’t use it I normally use my card because it’s
 much. I prefer paying in cash. easy, but I never write cheques.
 Unit 2 29');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'i ve got a card but i don t use it i normally use my card because it s much i prefer paying in cash easy but i never write cheques unit 2 29');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 30, 'Period 3 / Reading and comprehension
1 Read about a poet. Then answer the questions below.
 1 What kind of man does W.H. Davies seem to be, and what kind of life did he have?
 2 What do you think the lines from his famous poem mean?
William Henry Davies was born in Wales in 1871. In 1893, he
 travelled to North America, where he spent six years as a
 homeless person (or tramp), travelling around the country and
 doing various jobs when necessary. After an accident in which he
 lost part of his leg, he returned home and became a professional
 writer and poet. His best-known poem, Leisure, contains the
 famous lines ‘What is life if, full of care, We have no time to
 stand and stare*?’. W.H. Davies died in 1940.
 * stare = look closely
2 Read the poem. Then discuss the questions on page 61 in pairs or small groups.
Money
 by W.H. Davies
When I had money, money, O!
 I knew no joy till I went poor;
 For many a false man as a friend
 Came knocking all day at my door.
In this old style of poetry and folk
 Then felt I like a child that holds
 songs, the subject and verb are
 A trumpet that he must not blow often turned around (inverted).
 Because a man is dead; I dared
 Not speak to let this false world know. dared not = wasn’t brave enough');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 1 read about a poet then answer the questions below 1 what kind of man does w h davies seem to be and what kind of life did he have 2 what do you think the lines from his famous poem mean william henry davies was born in wales in 1871 in 1893 he travelled to north america where he spent six years as a homeless person or tramp travelling around the country and doing various jobs when necessary after an accident in which he lost part of his leg he returned home and became a professional writer and poet his best known poem leisure contains the famous lines what is life if full of care we have no time to stand and stare w h davies died in 1940 stare look closely 2 read the poem then discuss the questions on page 61 in pairs or small groups money by w h davies when i had money money o i knew no joy till i went poor for many a false man as a friend came knocking all day at my door in this old style of poetry and folk then felt i like a child that holds songs the subject and verb are a trumpet that he must not blow often turned around inverted because a man is dead i dared not speak to let this false world know dared not wasn t brave enough');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 30, 'Much have I thought of life, and seen ever = always
 How poor men’s hearts are ever light;
 And how their wives do hum like bees hum = make a happy sound
 About their work from morn till night.
 morn = morning
 So, when I hear these poor ones laugh,
 And see the rich ones coldly frown— frown = show with your face that
 Poor men, think I, need not go up you are not pleased
 So much as rich men should come down.
When I had money, money, O!
 My many friends proved all untrue; proved all untrue = all showed
 But now I have no money, O! themselves to be false in the end
 My friends are real, though very few.
30 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'much have i thought of life and seen ever always how poor men s hearts are ever light and how their wives do hum like bees hum make a happy sound about their work from morn till night morn morning so when i hear these poor ones laugh and see the rich ones coldly frown frown show with your face that poor men think i need not go up you are not pleased so much as rich men should come down when i had money money o my many friends proved all untrue proved all untrue all showed but now i have no money o themselves to be false in the end my friends are real though very few 30 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 31, 'Period 3 / Reading and comprehension
1 Why does the poet describe the people who knock at his door as ‘false’?
 A They had chosen the wrong door by mistake.
 B They could not be trusted as real friends.
 2 In the second verse, he compares himself as a man with money to a child who has a trumpet
 that he isn’t brave enough to blow. What is it that he felt he couldn’t say?
 A His ‘friends’ were not really friends at all.
 B Someone he knew had died.
 3 What do you think he means by saying that poor men don’t need to ‘go up’, but rich men
 ‘should come down’.
 A It is unfair that some people have so much more than others.
 B It would be better if rich people had less money.
 4 Do you think the last line sounds
 A happy?
 B sad?
 5 Looking at the poem and the life of the poet, do you think his opinions were based on
 A other people’s experiences?
 B the poet’s own experience?
3 Read the quotation from an article. Then discuss the questions in pairs or small groups.
 (You will read the whole article in Period 4.)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 1 why does the poet describe the people who knock at his door as false a they had chosen the wrong door by mistake b they could not be trusted as real friends 2 in the second verse he compares himself as a man with money to a child who has a trumpet that he isn t brave enough to blow what is it that he felt he couldn t say a his friends were not really friends at all b someone he knew had died 3 what do you think he means by saying that poor men don t need to go up but rich men should come down a it is unfair that some people have so much more than others b it would be better if rich people had less money 4 do you think the last line sounds a happy b sad 5 looking at the poem and the life of the poet do you think his opinions were based on a other people s experiences b the poet s own experience 3 read the quotation from an article then discuss the questions in pairs or small groups you will read the whole article in period 4');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 31, '‘It seems that a lot of people have forgotten something
 that nearly everyone used to think was obvious:
 money and happiness are not the same thing.
 I hesitate to write this, because someone
 will say that I am romanticising poverty.’
 1 If you romanticise something, you give an unrealistic picture of it, making it seem nicer than it really is.
 Who is more likely to ‘romanticise poverty’ – a rich person or a poor person?
 2 Do you think W.H. Davies can be accused of ‘romanticising poverty’ in his poem?
4 How would you say these lines in modern, conversational English?
 1 For many a false man as a friend came knocking all day at my door.
2 Much have I thought of life.
3 Poor men, think I, need not go up.
Unit 2 31');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'it seems that a lot of people have forgotten something that nearly everyone used to think was obvious money and happiness are not the same thing i hesitate to write this because someone will say that i am romanticising poverty 1 if you romanticise something you give an unrealistic picture of it making it seem nicer than it really is who is more likely to romanticise poverty a rich person or a poor person 2 do you think w h davies can be accused of romanticising poverty in his poem 4 how would you say these lines in modern conversational english 1 for many a false man as a friend came knocking all day at my door 2 much have i thought of life 3 poor men think i need not go up unit 2 31');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 32, 'Period 4 / Reading and comprehension
1 Read the text. Then choose the best title for the article.
 A Poor but happy
 B The true meaning of happiness
 C How much is enough?
(1) rich people aren’t happier than poor people. (2)
 this may seem to be a controversial statement to some, but there is enough evidence to be able to state
 this as a fact. Developments in biology and psychology now allow us to measure happiness more accurately
 than ever before, and the results are clear. Levels of stress and depression in richer countries are rising, with
 people reporting less, not more, satisfaction with their lives.
A recent study in the UK shows that overall happiness peaked in the mid-1970s and has been declining ever
 since. The researchers reached the conclusion that over a certain level (about £20,000 per person), ‘extra
 income is not associated with increased happiness’. (3) once basic human
 needs have been met, there is simply no point in getting richer.
It seems that a lot of people have forgotten something that nearly everyone used to think was
 obvious: money and happiness are not the same thing. I hesitate to write this, because someone
 will say that I am romanticising poverty. I am not. But I have lived in poor countries, and it was
 impossible not to notice that people there smile and laugh more, socialise more easily and complain
 less than people in the richer nations.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 1 read the text then choose the best title for the article a poor but happy b the true meaning of happiness c how much is enough 1 rich people aren t happier than poor people 2 this may seem to be a controversial statement to some but there is enough evidence to be able to state this as a fact developments in biology and psychology now allow us to measure happiness more accurately than ever before and the results are clear levels of stress and depression in richer countries are rising with people reporting less not more satisfaction with their lives a recent study in the uk shows that overall happiness peaked in the mid 1970s and has been declining ever since the researchers reached the conclusion that over a certain level about 20 000 per person extra income is not associated with increased happiness 3 once basic human needs have been met there is simply no point in getting richer it seems that a lot of people have forgotten something that nearly everyone used to think was obvious money and happiness are not the same thing i hesitate to write this because someone will say that i am romanticising poverty i am not but i have lived in poor countries and it was impossible not to notice that people there smile and laugh more socialise more easily and complain less than people in the richer nations');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 32, '(4) I am not saying that poverty causes happiness, but there does seem to be
 a lot of evidence that wealth causes unhappiness. Why, then, do people still spend so much time and effort
 on getting richer, even when they already have far more than they could ever need? Various theories have
 been suggested. (5) though, I am still unsure. (6) I
 can’t understand why anyone would need to buy another luxury car when they already have three or four.
 How many homes can you live in at any one time? The only explanation I can come up with is that it is a
 kind of addiction: when your life has been all about making money, that becomes your purpose, the reason
 you get up in the morning.
2 Phrases 1–6 are used to introduce sentences and show the writer’s attitude.
 Match them with their meanings a–f.
PHRASES MEANINGS
 1 To be honest, a Others may think differently
 2 Obviously, b This may not be true in all cases
 3 Admittedly, c Of course
 4 Put simply, d I’m telling the truth
 5 Personally, e This is the basic meaning
 6 Generally speaking, f I accept
3 Check your answers. Then add the phrases to the text in the correct places.
32 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 i am not saying that poverty causes happiness but there does seem to be a lot of evidence that wealth causes unhappiness why then do people still spend so much time and effort on getting richer even when they already have far more than they could ever need various theories have been suggested 5 though i am still unsure 6 i can t understand why anyone would need to buy another luxury car when they already have three or four how many homes can you live in at any one time the only explanation i can come up with is that it is a kind of addiction when your life has been all about making money that becomes your purpose the reason you get up in the morning 2 phrases 1 6 are used to introduce sentences and show the writer s attitude match them with their meanings a f phrases meanings 1 to be honest a others may think differently 2 obviously b this may not be true in all cases 3 admittedly c of course 4 put simply d i m telling the truth 5 personally e this is the basic meaning 6 generally speaking f i accept 3 check your answers then add the phrases to the text in the correct places 32 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 33, 'Period 4 / Reading and comprehension
4 Replace the underlined parts of the sentences with words from the text. (The sentences
 are in the same order as the words in the text.)
 1 The price of oil reached its highest point two years ago, but then began to fall.
2 The number of people feeling satisfied with their lives is becoming less.
3 Poverty is often connected with lack of education.
4 Most people want to have friendly contact with others at some times in their lives.
5 Being rich is no guarantee that you will have a happy life.
6 There are various kinds of habits that are hard to stop, like shopping, computer games or eating chocolate.
5 Look at the examples from the article. Then answer the questions below.
Examples
 Why do people still spend so much time and effort on getting richer?
 How many homes can you live in at any one time?
 The only explanation I can come up with is that it is a kind of addiction.
1 Which question is the third sentence an answer to?
 2 What might the answer be to the other question?
 3 Why doesn’t the writer give this answer?
6 Look back at the poem in Period 3. Then discuss the questions in pairs or small groups.
 1 Which opinions in the article are similar to those in the poem?
2 Do you agree that poor people are usually happier than rich people?
3 What are the ‘basic human needs’ referred to in the second paragraph of the article?
4 Why do you think some people feel the need to make more and more money?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 4 replace the underlined parts of the sentences with words from the text the sentences are in the same order as the words in the text 1 the price of oil reached its highest point two years ago but then began to fall 2 the number of people feeling satisfied with their lives is becoming less 3 poverty is often connected with lack of education 4 most people want to have friendly contact with others at some times in their lives 5 being rich is no guarantee that you will have a happy life 6 there are various kinds of habits that are hard to stop like shopping computer games or eating chocolate 5 look at the examples from the article then answer the questions below examples why do people still spend so much time and effort on getting richer how many homes can you live in at any one time the only explanation i can come up with is that it is a kind of addiction 1 which question is the third sentence an answer to 2 what might the answer be to the other question 3 why doesn t the writer give this answer 6 look back at the poem in period 3 then discuss the questions in pairs or small groups 1 which opinions in the article are similar to those in the poem 2 do you agree that poor people are usually happier than rich people 3 what are the basic human needs referred to in the second paragraph of the article 4 why do you think some people feel the need to make more and more money');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 33, 'I agree with the writer of the
 article. They just can’t stop. Maybe they feel that they need more
 money to make the future safer.
Unit 2 33');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'i agree with the writer of the article they just can t stop maybe they feel that they need more money to make the future safer unit 2 33');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 34, 'Period 5 / Writing
1 Read part of Mrs Kelani’s reply to your letter. Then discuss the questions below in pairs
 or small groups.
I can confirm that there is a fund for supporting events like the one you are planning and I enclose a proposal*
 form for you to fill in. I should inform you that priority is given to events that will benefit the whole community,
 socially and/or financially. Therefore, it will increase your chances of success if you explain on the form what
 benefits your proposal would bring to the town.
* proposal = formal suggestion
1 What will you call your event? 4 What kind of activities do you hope to include? (e.g. local
 2 When will it be? musicians, poetry, performances, food, local crafts)
 3 What is the idea behind the event 5 How will your event benefit the people of the town
 and what are the aims? socially and/or financially? (e.g. attracting visitors who
 might spend money)
2 Copy and complete the proposal form with the details you discussed.
Name of event:
 Date(s) of event:
 What is the idea behind your project and why is it needed?
 How will the event work and what kind of activities will be included?
 What are the possible benefits to the local community and who might benefit from the event?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 writing 1 read part of mrs kelani s reply to your letter then discuss the questions below in pairs or small groups i can confirm that there is a fund for supporting events like the one you are planning and i enclose a proposal form for you to fill in i should inform you that priority is given to events that will benefit the whole community socially and or financially therefore it will increase your chances of success if you explain on the form what benefits your proposal would bring to the town proposal formal suggestion 1 what will you call your event 4 what kind of activities do you hope to include e g local 2 when will it be musicians poetry performances food local crafts 3 what is the idea behind the event 5 how will your event benefit the people of the town and what are the aims socially and or financially e g attracting visitors who might spend money 2 copy and complete the proposal form with the details you discussed name of event date s of event what is the idea behind your project and why is it needed how will the event work and what kind of activities will be included what are the possible benefits to the local community and who might benefit from the event');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 34, '3 Write a formal letter.
 Your application for funding has been successful. The local government has promised a certain amount of
 money, but you think it may not be enough. Someone has suggested writing to local companies to see if
 they will donate some money in exchange for free advertising in the programme.
 Write a short, general letter to send to a number of different companies.
Dear Sir / Madam
 I am organising a cultural event and I am writing to ask whether you
The event, called , will take place
 and will include
 In this Unit you have learnt about:
 ▶▶ the meaning and history of money
▶▶ reading news headlines and stories
▶▶ verb to noun changes
In exchange for ▶▶ similes
▶▶ reading poetry
▶▶ formal and informal style
 I look forward
 ▶▶ writing formal letters
 Yours faithfully
 ▶▶ writing proposal forms
34 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 write a formal letter your application for funding has been successful the local government has promised a certain amount of money but you think it may not be enough someone has suggested writing to local companies to see if they will donate some money in exchange for free advertising in the programme write a short general letter to send to a number of different companies dear sir madam i am organising a cultural event and i am writing to ask whether you the event called will take place and will include in this unit you have learnt about the meaning and history of money reading news headlines and stories verb to noun changes in exchange for similes reading poetry formal and informal style i look forward writing formal letters yours faithfully writing proposal forms 34 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 35, 'Period 6 / Literature
1 Read the short introduction to the next part of the play. Then discuss the questions below
 in pairs or small groups.
A short time later, Benvolio and Mercutio are walking in the town when they see Tybalt and some
 other young members of the Capulet family.
1 What do you think will happen when the two friends meet Tybalt and the Capulets?
 2 How might Romeo be affected by what happens?
2 Read Extract 4 on pages 98–99 to see if your ideas are correct. Then answer the
 questions.
 1 What does Romeo mean when he tells Tybalt, ‘I have a reason to love you’ and ‘your name is as
 important to me as my own’?
2 Why does Mercutio fight Tybalt?
3 How does Tybalt kill Mercutio? Is it a fair fight?
4 What makes Romeo change his mind and decide to fight? How is this connected with his love for Juliet?
5 Why does the Prince decide not to punish Romeo with death? How does he punish him instead?
6 Look at the picture. Which part of the fight does it show, and who are the people?
Unit 2 35');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 literature 1 read the short introduction to the next part of the play then discuss the questions below in pairs or small groups a short time later benvolio and mercutio are walking in the town when they see tybalt and some other young members of the capulet family 1 what do you think will happen when the two friends meet tybalt and the capulets 2 how might romeo be affected by what happens 2 read extract 4 on pages 98 99 to see if your ideas are correct then answer the questions 1 what does romeo mean when he tells tybalt i have a reason to love you and your name is as important to me as my own 2 why does mercutio fight tybalt 3 how does tybalt kill mercutio is it a fair fight 4 what makes romeo change his mind and decide to fight how is this connected with his love for juliet 5 why does the prince decide not to punish romeo with death how does he punish him instead 6 look at the picture which part of the fight does it show and who are the people unit 2 35');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 36, 'Period 6 / Literature
3 Look at the suggestions about what Romeo could do now. Then discuss the questions
 below in pairs.
a He could run away
 somewhere else and
 b Perhaps he should stay
 take Juliet with him.
 in Verona and ask Friar
 Laurence to hide him.
c I think his only choice is to
 obey the law. He has to go
 away and forget about Juliet.
1 Which suggestion do you think is best?
2 What are the possible problems of each suggestion?
 a
 b
 c
 3 Can you think of any other possibilities?
4 Compare your answers with another pair.
5 Read what happens next. Then answer the questions below.
The next morning, Romeo has to leave Verona. Juliet is of course sad, but the situation gets worse
 when her father decides that she should marry Paris. She can’t explain why this Why is it impossible, and
 is impossible and doesn’t know what to do. She goes to see Friar Laurence, who why can’t she explain?
explains a plan that he has thought of.
1 What do you think Friar Laurence’s plan might be?
 2 What advice would you give to Romeo and Juliet at this point in the story?
36 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 literature 3 look at the suggestions about what romeo could do now then discuss the questions below in pairs a he could run away somewhere else and b perhaps he should stay take juliet with him in verona and ask friar laurence to hide him c i think his only choice is to obey the law he has to go away and forget about juliet 1 which suggestion do you think is best 2 what are the possible problems of each suggestion a b c 3 can you think of any other possibilities 4 compare your answers with another pair 5 read what happens next then answer the questions below the next morning romeo has to leave verona juliet is of course sad but the situation gets worse when her father decides that she should marry paris she can t explain why this why is it impossible and is impossible and doesn t know what to do she goes to see friar laurence who why can t she explain explains a plan that he has thought of 1 what do you think friar laurence s plan might be 2 what advice would you give to romeo and juliet at this point in the story 36 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 38, '3
 UNIT
Past history?
 1 Read the quotation. Then discuss the questions below in pairs or small groups.
‘That’s all past history. Let’s forget it and look towards the future.’
 The phrase ‘(all) past history’ usually suggests something that is finished and not related to the present.
 Why do you think the title of this unit has a question mark? What does it say about the past and history?
2 Read the two texts about similar events. Then complete the tasks below.
Text A
 As it turned out, the cease-fire didn’t last, and before long the bombing and shooting began again, worse
 than before. Our position was becoming very difficult. It was dangerous to go out to the shops or visit
 friends and family, and at night we couldn’t sleep. During the daytime, though, I remember I would go out
 with other boys collecting used bullets and pretending to be soldiers. We were making the best of a bad
 situation, as children often do.
Text B
 In April 1948, the year after the fall of Haifa, Zionist gangs attacked and occupied the western areas of
 Jerusalem. Some families had already escaped, and those that remained did not have the weapons or
 leadership to offer organised resistance and defend their homes. In theory, British Mandate forces were
 there to protect them, but unfortunately they didn’t intervene. Many Palestinian families were forced into
 exile as a result.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 unit past history 1 read the quotation then discuss the questions below in pairs or small groups that s all past history let s forget it and look towards the future the phrase all past history usually suggests something that is finished and not related to the present why do you think the title of this unit has a question mark what does it say about the past and history 2 read the two texts about similar events then complete the tasks below text a as it turned out the cease fire didn t last and before long the bombing and shooting began again worse than before our position was becoming very difficult it was dangerous to go out to the shops or visit friends and family and at night we couldn t sleep during the daytime though i remember i would go out with other boys collecting used bullets and pretending to be soldiers we were making the best of a bad situation as children often do text b in april 1948 the year after the fall of haifa zionist gangs attacked and occupied the western areas of jerusalem some families had already escaped and those that remained did not have the weapons or leadership to offer organised resistance and defend their homes in theory british mandate forces were there to protect them but unfortunately they didn t intervene many palestinian families were forced into exile as a result');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 38, '1 Discuss the main difference(s) between the two texts.
 2 Which phrasal verb at the beginning of Text A suggests that things didn’t happen as expected?
 3 ‘… the cease-fire didn’t last, and before long the bombing and shooting began again …’
 1 A cease-fire is
 A the final end to a war or battle.
 B an agreement to stop fighting for a time.
 2 The phrase before long means
 A soon afterwards.
 B much later.
 4 ‘I remember I would go out with other boys …’
 In this sentence, the modal verb would means the same as
 A used to.
 B wanted to.
 5 1 Which phrase in Text B suggests an intended idea that didn’t actually happen?
 2 Do you know a similar phrase that means the opposite of this one?
38 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 discuss the main difference s between the two texts 2 which phrasal verb at the beginning of text a suggests that things didn t happen as expected 3 the cease fire didn t last and before long the bombing and shooting began again 1 a cease fire is a the final end to a war or battle b an agreement to stop fighting for a time 2 the phrase before long means a soon afterwards b much later 4 i remember i would go out with other boys in this sentence the modal verb would means the same as a used to b wanted to 5 1 which phrase in text b suggests an intended idea that didn t actually happen 2 do you know a similar phrase that means the opposite of this one 38 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 39, 'Period 1 / Reading and comprehension
6 ‘… they failed to intervene …’
 The verb intervene means
 A to have a personal interest in the result.
 B to put yourself between two competing sides.
3 The words and phrases below are all connected with ways of telling what happened in
 the past. Match them with their meanings. Use a dictionary to help if necessary.
WORDS AND PHRASES MEANINGS
 1 first person a story of someone else’s life
 2 third person b I / me or we / us
 3 biography c from a personal point of view
 4 autobiography d story by someone who saw what happened
 5 memoir e story of the writer’s life
 6 objective (adjective) f telling a story
 7 subjective (adjective) g personal recording of memories
 8 eye-witness account h he / she / him / her or they / them
 9 narrative (noun or adjective) i not including personal opinions
4 Arrange the words and phrases from Activity 3 into two lists.
 first person narrative third person narrative
5 Discuss the question in pairs or small groups.
 If you want to know what happened in the past, what are the advantages of these three types of text?
 ▸ a memoir or autobiography looking back at the events
▸ an objective historical study
▸ an eye-witness account written or recorded at the time
Unit 3 39');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 6 they failed to intervene the verb intervene means a to have a personal interest in the result b to put yourself between two competing sides 3 the words and phrases below are all connected with ways of telling what happened in the past match them with their meanings use a dictionary to help if necessary words and phrases meanings 1 first person a story of someone else s life 2 third person b i me or we us 3 biography c from a personal point of view 4 autobiography d story by someone who saw what happened 5 memoir e story of the writer s life 6 objective adjective f telling a story 7 subjective adjective g personal recording of memories 8 eye witness account h he she him her or they them 9 narrative noun or adjective i not including personal opinions 4 arrange the words and phrases from activity 3 into two lists first person narrative third person narrative 5 discuss the question in pairs or small groups if you want to know what happened in the past what are the advantages of these three types of text a memoir or autobiography looking back at the events an objective historical study an eye witness account written or recorded at the time unit 3 39');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 40, 'Period 2 / Reading and comprehension
1 Look at the map and discuss the questions in pairs or small groups.
Numbers of Palestinians
 in Diaspora
1 What does the map show?
 2 Do you have relatives who live outside Palestine? Where do they live, and where are their families
 originally from?
2 Read the text quickly. Then answer the questions.
 1 What period is the text about?
 2 Where was the writer living?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 look at the map and discuss the questions in pairs or small groups numbers of palestinians in diaspora 1 what does the map show 2 do you have relatives who live outside palestine where do they live and where are their families originally from 2 read the text quickly then answer the questions 1 what period is the text about 2 where was the writer living');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 40, 'It’s estimated that, as a result of the Nakba, over 700,000 Palestinians were forced to leave their homes in 1948
 and 1949 (about 80% of the original population), with more to follow. Today, there are more Palestinians living
 abroad than in Palestine itself, mostly in Jordan or other Arab states but also in the USA, Europe and other
 non-Arab countries.
 At the time, I don’t think we completely realised the full scale of this Diaspora, but I do remember our home in
 New York became a meeting place for many displaced Palestinians, mostly young men. My aunt would cook
 them Palestinian food and it became a ‘home from home’ for them. In return, they would have to suffer her
 insistent questioning about their backgrounds. What town or village were they from? Who were their relatives?
 These kinds of questions have always been part of normal conversation among Palestinians, but I now realise
 the deeper importance that they had after 1948. It was a way to reassure ourselves that these places had not
 disappeared, as if simply by naming them they could be preserved in reality. The constant discussions about
 people’s origins and backgrounds were a way of returning to their homeland, at least in imagination.
 What people sometimes forget is that for us, the idea of return was a very real one. ‘It’s our home,’ people
 would say, ‘so how is it possible that we won’t be going back soon? Surely the rest of the world can see how
 unfairly we’ve been treated, and won’t allow it to continue.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'it s estimated that as a result of the nakba over 700 000 palestinians were forced to leave their homes in 1948 and 1949 about 80 of the original population with more to follow today there are more palestinians living abroad than in palestine itself mostly in jordan or other arab states but also in the usa europe and other non arab countries at the time i don t think we completely realised the full scale of this diaspora but i do remember our home in new york became a meeting place for many displaced palestinians mostly young men my aunt would cook them palestinian food and it became a home from home for them in return they would have to suffer her insistent questioning about their backgrounds what town or village were they from who were their relatives these kinds of questions have always been part of normal conversation among palestinians but i now realise the deeper importance that they had after 1948 it was a way to reassure ourselves that these places had not disappeared as if simply by naming them they could be preserved in reality the constant discussions about people s origins and backgrounds were a way of returning to their homeland at least in imagination what people sometimes forget is that for us the idea of return was a very real one it s our home people would say so how is it possible that we won t be going back soon surely the rest of the world can see how unfairly we ve been treated and won t allow it to continue');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 41, 'Period 2 / Reading and comprehension
3 Replace the underlined parts of the sentences with words from the text. (The sentences
 are in the same order as the words in the text.)
 1 He explained the real size of the problem we were facing.
 2 As a result of the disaster, thousands of people have been forced to leave their homes.
3 It’s hard to refuse her because she’s very unlikely to give up or take no for an answer.
4 The President tried his best to make people stop worrying about the situation.
5 People think we have continuous and endless sunshine here, but it does rain sometimes.
4 Answer the questions.
 1 ‘… over 700,000 Palestinians were forced to leave their home ... with more to follow.’
 What does more refer to?
2 ‘… it became a “home from home” for them.’
 What does the writer mean by home from home?
3 ‘… about people’s origins and backgrounds …’
 What is the difference between the meaning of origin and background?
4 ‘… the deeper importance that they had after 1948.’
 What does they refer to?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 3 replace the underlined parts of the sentences with words from the text the sentences are in the same order as the words in the text 1 he explained the real size of the problem we were facing 2 as a result of the disaster thousands of people have been forced to leave their homes 3 it s hard to refuse her because she s very unlikely to give up or take no for an answer 4 the president tried his best to make people stop worrying about the situation 5 people think we have continuous and endless sunshine here but it does rain sometimes 4 answer the questions 1 over 700 000 palestinians were forced to leave their home with more to follow what does more refer to 2 it became a home from home for them what does the writer mean by home from home 3 about people s origins and backgrounds what is the difference between the meaning of origin and background 4 the deeper importance that they had after 1948 what does they refer to');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 41, '5 Discuss the questions in pairs or small groups.
 1 Why does the writer begin by giving facts and numbers?
 2 Roughly what period in history does the text look back to?
 3 Why didn’t the writer and his family realise at the time how large the Diaspora was?
 4 Why are names and backgrounds especially important at this time?
 5 ‘Surely the rest of the world can see how unfairly we’ve been treated, and won’t allow it to continue.’
 1 Looking back and knowing what happened later in the 1950s, 60s and 70s, how does this view of
 the situation now sound?
 A sad?
 B foolish?
 C moving?
 2 Do you think the writer intends it to sound this way? Why?
Unit 3 41');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 discuss the questions in pairs or small groups 1 why does the writer begin by giving facts and numbers 2 roughly what period in history does the text look back to 3 why didn t the writer and his family realise at the time how large the diaspora was 4 why are names and backgrounds especially important at this time 5 surely the rest of the world can see how unfairly we ve been treated and won t allow it to continue 1 looking back and knowing what happened later in the 1950s 60s and 70s how does this view of the situation now sound a sad b foolish c moving 2 do you think the writer intends it to sound this way why unit 3 41');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 42, 'Period 3 / Reading and comprehension
1 Look at the title of the article and the picture. Then discuss these questions in pairs or
 small groups.
 1 What do you know about the famous event shown in the picture?
 2 1 What do real bridges do?
 2 What kind of bridges is the title referring to?
 3 How do you think the title and the photo are connected?
2 Read the first part of the article (the second part is in Period 4). Then complete the
 tasks on page 89.
Building bridges to the world
 After the 1948 disaster, over 700,000 Palestinians lost everything and were forced into a Diaspora that spread round
 the planet. For many years afterwards, the Palestinian cause received little attention or understanding from the world.
That changed dramatically in 1974, when the late national leader, President Yassir Arafat, stepped onto the world’s
 political stage to speak to the United Nations. His famous words rang out: ‘Today, I have come bearing an olive
 5 branch and a freedom fighter’s gun. Do not let the olive branch fall from my hand.’
This landmark speech showed the world two things: first that the Palestinian cause could not be forgotten, and
 secondly that there really could be a peaceful way forward. Arafat’s words also affected Palestinians deeply. They
 made many realise that it was necessary to build bridges between Palestine and the West. This was the way to
 create international understanding and, one day, a free and independent Palestine.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 1 look at the title of the article and the picture then discuss these questions in pairs or small groups 1 what do you know about the famous event shown in the picture 2 1 what do real bridges do 2 what kind of bridges is the title referring to 3 how do you think the title and the photo are connected 2 read the first part of the article the second part is in period 4 then complete the tasks on page 89 building bridges to the world after the 1948 disaster over 700 000 palestinians lost everything and were forced into a diaspora that spread round the planet for many years afterwards the palestinian cause received little attention or understanding from the world that changed dramatically in 1974 when the late national leader president yassir arafat stepped onto the world s political stage to speak to the united nations his famous words rang out today i have come bearing an olive 5 branch and a freedom fighter s gun do not let the olive branch fall from my hand this landmark speech showed the world two things first that the palestinian cause could not be forgotten and secondly that there really could be a peaceful way forward arafat s words also affected palestinians deeply they made many realise that it was necessary to build bridges between palestine and the west this was the way to create international understanding and one day a free and independent palestine');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 42, '10 The years since the national leader President Arafat’s speech to the UN have not been easy, and there have been
 many setbacks. Yet there are also reasons for optimism. In recent years, as a result of the continuous diplomatic
 struggle of the present Palestinian leadership, under their representative President Mahmoud Abbas, more and
 more countries have officially recognised Palestine as an independent state, and in 2012 the United Nations General
 Assembly voted to upgrade the status of the Palestinians to that of a ‘non-member observer state’. There is hope
 15 that at last, thanks to the efforts of Palestinians around the world, the tide has finally turned.
42 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '10 the years since the national leader president arafat s speech to the un have not been easy and there have been many setbacks yet there are also reasons for optimism in recent years as a result of the continuous diplomatic struggle of the present palestinian leadership under their representative president mahmoud abbas more and more countries have officially recognised palestine as an independent state and in 2012 the united nations general assembly voted to upgrade the status of the palestinians to that of a non member observer state there is hope 15 that at last thanks to the efforts of palestinians around the world the tide has finally turned 42 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 43, 'Period 3 / Reading and comprehension
1 Match the words and phrases from the text with their meanings.
WORDS AND PHRASES FROM THE TEXT MEANINGS
1 cause a position
 2 late b raise to a higher or better level
 3 rang out c an idea people support or fight for
 4 setbacks d be heard strongly and clearly
 5 diplomatic e no longer living
 6 struggle f connected with high-level discussions
 7 representative g a fight or a difficult task
 8 upgrade h problems that stop progress
 9 status i person speaking or acting for others
2 Use the words in Part 1 and phrases to complete the sentences.
 1 He argued for a solution to the problem rather than a military one.
 2 It will be a long with many , but we will succeed
 in the end.
 3 I need to my computer to a better model.
 4 We need to bring our to the world’s attention and get them to support it.
 5 She wrote the book in memory of her husband.
 6 They are sending a to the discussions to make their opinions known.
 7 As a Professor, she has a high at the university.
 8 The noise of a shot suddenly , making us all jump.
3 What do these words, highlighted in the text, refer to?
 1 That (line 3)
2 They (line 7)
3 This (line 8)
4 Answer the questions.
 1 What is the symbolic meaning of the olive branch and gun that President Arafat said he was holding?
2 What choice was he offering to the world?
3 What did he mean when he said ‘Do not let the olive branch fall from my hand’?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 reading and comprehension 1 match the words and phrases from the text with their meanings words and phrases from the text meanings 1 cause a position 2 late b raise to a higher or better level 3 rang out c an idea people support or fight for 4 setbacks d be heard strongly and clearly 5 diplomatic e no longer living 6 struggle f connected with high level discussions 7 representative g a fight or a difficult task 8 upgrade h problems that stop progress 9 status i person speaking or acting for others 2 use the words in part 1 and phrases to complete the sentences 1 he argued for a solution to the problem rather than a military one 2 it will be a long with many but we will succeed in the end 3 i need to my computer to a better model 4 we need to bring our to the world s attention and get them to support it 5 she wrote the book in memory of her husband 6 they are sending a to the discussions to make their opinions known 7 as a professor she has a high at the university 8 the noise of a shot suddenly making us all jump 3 what do these words highlighted in the text refer to 1 that line 3 2 they line 7 3 this line 8 4 answer the questions 1 what is the symbolic meaning of the olive branch and gun that president arafat said he was holding 2 what choice was he offering to the world 3 what did he mean when he said do not let the olive branch fall from my hand');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 43, '4 How did the speech change the way many Palestinians thought about their relationship with the
 rest of the world?
Unit 3 43');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 how did the speech change the way many palestinians thought about their relationship with the rest of the world unit 3 43');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 44, 'Period 4 / Reading and comprehension
1 Look at the pictures. Then answer the question in pairs or small groups.
 What do you know about these people?
 ▸ where and when they were born
 ▸ what they did in their lives
 ▸ what connection there is between them
Mahmoud Darwish Hisham Sharabi Edward Said/Saed
2 Read the second part of the article from Period 3. Then complete the tasks on page 91.
Along with President Arafat, other prominent representatives of this Palestinian generation in exile played a vital
 role in bringing the cause to the world’s attention. One of these was the great writer and academic Edward Said,
 originally from Jerusalem, who fought with all the strength of his great mind for freedom, equality and justice in
 general, and for the future of Palestine in particular. On his death, the poet Mahmoud Darwish, himself an important
 5 and well-known international figure, wrote: ‘I cannot say goodbye to Edward Said, so present is he among and
 within us, and so alive around the world.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 1 look at the pictures then answer the question in pairs or small groups what do you know about these people where and when they were born what they did in their lives what connection there is between them mahmoud darwish hisham sharabi edward said saed 2 read the second part of the article from period 3 then complete the tasks on page 91 along with president arafat other prominent representatives of this palestinian generation in exile played a vital role in bringing the cause to the world s attention one of these was the great writer and academic edward said originally from jerusalem who fought with all the strength of his great mind for freedom equality and justice in general and for the future of palestine in particular on his death the poet mahmoud darwish himself an important 5 and well known international figure wrote i cannot say goodbye to edward said so present is he among and within us and so alive around the world');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 44, 'Another great Palestinian intellectual was Hisham Sharabi (1927–2005), originally from Jaffa, and later an important
 professor at Georgetown University near Washington. Like Said and other Palestinians, he worked all his life to
 improve western understanding of Arab and Palestinian issues. He was editor of the Journal of Palestine Studies, and
 10 wrote many books, including his famous Introduction to the Study of Arab Society (1975). He also became well known
 for his television appearances and his journalism, as well as creating the Arab-American Cultural Foundation, which
 builds American understanding of Arab and Islamic culture, and setting up the Jerusalem Fund, a foundation that
 provides scholarships for students from Palestine.
Sharabi wrote about his ‘bitterness and anger’ when, in 1993, he returned to Jaffa, his home town, to make a
 15 documentary: ‘As I stood there, I could hear people speaking Russian, probably recent immigrants from the old
 Soviet Union. They were full citizens in my country, and I was there only on a limited Israeli tourist visa.’ However, he
 went on to say that the only way forward was a political compromise founded on justice and international law and
 UN Security Council resolutions. For him, this compromise had to include the Right of Return.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'another great palestinian intellectual was hisham sharabi 1927 2005 originally from jaffa and later an important professor at georgetown university near washington like said and other palestinians he worked all his life to improve western understanding of arab and palestinian issues he was editor of the journal of palestine studies and 10 wrote many books including his famous introduction to the study of arab society 1975 he also became well known for his television appearances and his journalism as well as creating the arab american cultural foundation which builds american understanding of arab and islamic culture and setting up the jerusalem fund a foundation that provides scholarships for students from palestine sharabi wrote about his bitterness and anger when in 1993 he returned to jaffa his home town to make a 15 documentary as i stood there i could hear people speaking russian probably recent immigrants from the old soviet union they were full citizens in my country and i was there only on a limited israeli tourist visa however he went on to say that the only way forward was a political compromise founded on justice and international law and un security council resolutions for him this compromise had to include the right of return');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 44, 'Sadly, none of these great Palestinians lived to see the end of the Diaspora. They did, however, inspire a new
 20 generation to follow in their footsteps. Motivated by love of country and highly educated, they have risen, often
 from poor beginnings, to importance and success across the arts and sciences. Today, they continue to build bridges
 of understanding that will one day carry the Palestinian nation home.
44 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'sadly none of these great palestinians lived to see the end of the diaspora they did however inspire a new 20 generation to follow in their footsteps motivated by love of country and highly educated they have risen often from poor beginnings to importance and success across the arts and sciences today they continue to build bridges of understanding that will one day carry the palestinian nation home 44 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 45, 'Period 4 / Reading and comprehension
1 Replace the underlined parts of the sentences with words from the text. (The sentences are in the
 same order as the words in the text.)
 1 He is a well known and important person in the country’s history.
 2 When one side has all the advantages, there can be no fair balance.
 3 They are convinced of the fairness of their demands.
 4 He was both a politician and an intelligent, academic person.
 5 There are many problems that need to be discussed before we can reach a solution.
6 The government is trying to control the number of people coming from other places to live in
 the country.
 7 I’m sure we can reach some kind of acceptance that not all demands will be achieved.
8 My opinions are all based on the idea of human rights.
 9 This book will give good ideas to anyone who wants to succeed in life.
 10 She was encouraged to do something by her wish to help other people.
2 Explain in your own words why Mahmoud Darwish was unable to say goodbye to Edward Said.
3 Say what non-academic work Hisham Sharabi did to help the Palestinian cause.
4 What was the issue on which Sharabi refused to compromise?
5 Looking at the whole article (including the part that you read in Period 3), say what these dates refer to.
 1948
 The year when
 1974
 The year when
 2012
 The year when
 1927
 The year when
 1975
 The year when
 1993
 The year when
Unit 3 45');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 reading and comprehension 1 replace the underlined parts of the sentences with words from the text the sentences are in the same order as the words in the text 1 he is a well known and important person in the country s history 2 when one side has all the advantages there can be no fair balance 3 they are convinced of the fairness of their demands 4 he was both a politician and an intelligent academic person 5 there are many problems that need to be discussed before we can reach a solution 6 the government is trying to control the number of people coming from other places to live in the country 7 i m sure we can reach some kind of acceptance that not all demands will be achieved 8 my opinions are all based on the idea of human rights 9 this book will give good ideas to anyone who wants to succeed in life 10 she was encouraged to do something by her wish to help other people 2 explain in your own words why mahmoud darwish was unable to say goodbye to edward said 3 say what non academic work hisham sharabi did to help the palestinian cause 4 what was the issue on which sharabi refused to compromise 5 looking at the whole article including the part that you read in period 3 say what these dates refer to 1948 the year when 1974 the year when 2012 the year when 1927 the year when 1975 the year when 1993 the year when unit 3 45');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 46, 'Period 5 / Writing
1 Discuss the questions in pairs or small groups.
 Imagine (if necessary) that you come from a family that used to live in one of the villages depopulated
 and/or destroyed by the Israelis in 1948.
 1 Where was the village?
 2 What kind of place was it?
 3 What was life there like before 1948?
 4 Where did your family go when they were forced to leave?
 5 What was their life like in the new place?
2 Write a short first person autobiography, based on the ideas from your discussion in
 Activity 1.
 ▸ Include details of life before the Nakba, either from imagination or from what your family has told you.
 ▸ Describe the leaving and where the family went.
 ▸ Say what effect the Nakba had on you and your family.
 ▸ Add a conclusion about how people kept the memory alive and their hope for a Right of Return.
My parents have passed down the memory of our village before the 1948 Nakba. It was
In this Unit you have learnt about:
 ▶▶ different views of history
▶▶ the Palestinian Nakba and Diaspora
▶▶ the work of President Yassir Arafat and Palestinian intellectuals
▶▶ non-literal or figurative language
▶▶ writing short biographies
46 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 writing 1 discuss the questions in pairs or small groups imagine if necessary that you come from a family that used to live in one of the villages depopulated and or destroyed by the israelis in 1948 1 where was the village 2 what kind of place was it 3 what was life there like before 1948 4 where did your family go when they were forced to leave 5 what was their life like in the new place 2 write a short first person autobiography based on the ideas from your discussion in activity 1 include details of life before the nakba either from imagination or from what your family has told you describe the leaving and where the family went say what effect the nakba had on you and your family add a conclusion about how people kept the memory alive and their hope for a right of return my parents have passed down the memory of our village before the 1948 nakba it was in this unit you have learnt about different views of history the palestinian nakba and diaspora the work of president yassir arafat and palestinian intellectuals non literal or figurative language writing short biographies 46 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 48, 'Period 6 / Literature
1 To help you remember what happens in the second part of the play, work in pairs to put
 these events in the correct order. Number them from 1 to 8.
 Romeo kills Tybalt.
 Juliet kills herself.
 Romeo has to leave Verona.
 Friar Laurence explains his plan to Juliet.
 Romeo kills himself.
 Juliet drinks Friar Laurence’s liquid.
 Tybalt kills Mercutio.
 Romeo hears that Juliet has died.
2 Discuss the question in pairs or small groups. Then read the ending of the play (Extract 8)
 on page 101.
 With the two lovers both dead, can anything good come from their deaths?
3 Read the quotation. Then answer the questions below.
‘Morning has brought with it a sad peace.’
1 Who said these words and who did they say them to?
2 In what situation were the characters when it was said?
3 What do you think ‘a sad peace’ means?
4 How do you think the characters feel at this point?
4 Discuss the questions in pairs or small groups.
 1 Some critics believe that Romeo and Juliet is not a ‘real tragedy’. Can you see why they think this?
 (Think about the characters and actions of Romeo and Juliet, Friar Laurence’s plan and what leads to
 their death.)
 2 In Shakespeare’s time, killing yourself (also called taking your own life, or suicide) was an unacceptable
 action, as it still is today in both Christian and Islamic religions. Instead of taking such an extreme way
 out of their problems, what do you think Romeo and Juliet could have done to solve them in a more
 acceptable way?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 literature 1 to help you remember what happens in the second part of the play work in pairs to put these events in the correct order number them from 1 to 8 romeo kills tybalt juliet kills herself romeo has to leave verona friar laurence explains his plan to juliet romeo kills himself juliet drinks friar laurence s liquid tybalt kills mercutio romeo hears that juliet has died 2 discuss the question in pairs or small groups then read the ending of the play extract 8 on page 101 with the two lovers both dead can anything good come from their deaths 3 read the quotation then answer the questions below morning has brought with it a sad peace 1 who said these words and who did they say them to 2 in what situation were the characters when it was said 3 what do you think a sad peace means 4 how do you think the characters feel at this point 4 discuss the questions in pairs or small groups 1 some critics believe that romeo and juliet is not a real tragedy can you see why they think this think about the characters and actions of romeo and juliet friar laurence s plan and what leads to their death 2 in shakespeare s time killing yourself also called taking your own life or suicide was an unacceptable action as it still is today in both christian and islamic religions instead of taking such an extreme way out of their problems what do you think romeo and juliet could have done to solve them in a more acceptable way');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 49, 'Period 6 / Literature
3 Which of these opinions do you agree with most? Why?
It’s a romantic play that shows
 how strong love can be.
 It’s only a play, written to entertain people.
 There’s no need to take it so seriously.
4 Did you enjoy reading the play? Why? / Why not?
5 Would you like to see the play in a theatre or as a film? How would it be different from studying it
 in class?
There are several film versions of the play but one of the best, if available, is the one made by the
 Italian director Franco Zeffirelli in 1968. There is also a part near the end of the more recent film
 Shakespeare in Love that gives a good picture of what it might have been like to see the play in an
 Elizabethan theatre.
Unit 3 49');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 literature 3 which of these opinions do you agree with most why it s a romantic play that shows how strong love can be it s only a play written to entertain people there s no need to take it so seriously 4 did you enjoy reading the play why why not 5 would you like to see the play in a theatre or as a film how would it be different from studying it in class there are several film versions of the play but one of the best if available is the one made by the italian director franco zeffirelli in 1968 there is also a part near the end of the more recent film shakespeare in love that gives a good picture of what it might have been like to see the play in an elizabethan theatre unit 3 49');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 50, 'ROMEO AND JULIET
 1
 Damn both your families I hope both Extract 4 (Act 3, Scene 1)
 your families go to hell.
 Benvolio: Oh no, here come the Capulets.
 [Tries to pull Mercutio away]
 Mercutio: I don’t care! I’m not going anywhere!
 Tybalt: Good afternoon, gentlemen. May I speak with one of you for a
 moment?
 Mercutio: Are you sure you only want to speak? How about fighting, too?
 Tybalt: If you give me a reason for that, you will find that I am quite ready, sir.
 [Enter Romeo]
 Ah, here’s the man I want to talk to. Romeo, you are a villain.
 Romeo: Tybalt, it is only because I have a reason to love you that I can
 control my anger at that greeting. I am not a villain. So goodbye. You do
 not know me. [Turns to go]
 Tybalt: Nothing can right the wrong you have done me. Turn and take out
 your sword!
 Romeo: I tell you that I have never wronged you. I have more reasons to
 love you than you could know. So, forget all this, good Capulet – your
 name is as important to me as my own.
 * The idea of honour – how people see Mercutio: [Angrily] Oh how calmly and dishonourably* you give in to him!
 you and your family – was especially [He takes out his sword] Tybalt, you rat-catcher, will you fight?
 important for people at this time. It
 is probably the main reason why the Tybalt: What do you want from me?
 fighting between the two families has
 continued for so long. Here, Mercutio Mercutio: Your life! Now will you take out your sword? Be quick, or I shall
 thinks that by refusing to fight, Romeo
 is bringing ‘dishonour’ to himself and cut off your ears first.
 his family.
 Tybalt: I shall fight you. [He takes out his sword]
 Romeo: Gentle Mercutio, put your sword away.
 Mercutio: [to Tybalt] Come on, sir, let’s see these clever moves everyone
 talks about so much.
 [They fight]
 Romeo: [Holding up his sword] Take out your sword, Benvolio. Let’s knock
 down their swords. Gentlemen, stop this! [Romeo tries to stop them
 fighting with his sword] Tybalt, Mercutio! The Prince has told you never
 to fight like this in the streets of Verona. Stop, Tybalt! Good Mercutio!
 [Romeo stands between them, and Tybalt steps forward and stabs Mercutio
 under Romeo’s arm. Mercutio falls to the ground. Exit Tybalt]
 Mercutio: I am hurt. Damn both your families!1 I am dying. [Looks for Tybalt]
 Has he gone? Did I not hurt him at all? [Holds his wound]
 Romeo: [Hurrying to Mercutio’s side] Be brave, man. The wound cannot be
 too bad.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'romeo and juliet 1 damn both your families i hope both extract 4 act 3 scene 1 your families go to hell benvolio oh no here come the capulets tries to pull mercutio away mercutio i don t care i m not going anywhere tybalt good afternoon gentlemen may i speak with one of you for a moment mercutio are you sure you only want to speak how about fighting too tybalt if you give me a reason for that you will find that i am quite ready sir enter romeo ah here s the man i want to talk to romeo you are a villain romeo tybalt it is only because i have a reason to love you that i can control my anger at that greeting i am not a villain so goodbye you do not know me turns to go tybalt nothing can right the wrong you have done me turn and take out your sword romeo i tell you that i have never wronged you i have more reasons to love you than you could know so forget all this good capulet your name is as important to me as my own the idea of honour how people see mercutio angrily oh how calmly and dishonourably you give in to him you and your family was especially he takes out his sword tybalt you rat catcher will you fight important for people at this time it is probably the main reason why the tybalt what do you want from me fighting between the two families has continued for so long here mercutio mercutio your life now will you take out your sword be quick or i shall thinks that by refusing to fight romeo is bringing dishonour to himself and cut off your ears first his family tybalt i shall fight you he takes out his sword romeo gentle mercutio put your sword away mercutio to tybalt come on sir let s see these clever moves everyone talks about so much they fight romeo holding up his sword take out your sword benvolio let s knock down their swords gentlemen stop this romeo tries to stop them fighting with his sword tybalt mercutio the prince has told you never to fight like this in the streets of verona stop tybalt good mercutio romeo stands between them and tybalt steps forward and stabs mercutio under romeo s arm mercutio falls to the ground exit tybalt mercutio i am hurt damn both your families 1 i am dying looks for tybalt has he gone did i not hurt him at all holds his wound romeo hurrying to mercutio s side be brave man the wound cannot be too bad');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 51, 'Mercutio: Oh, it is enough, it will do. Ask for me tomorrow and you will * grave has two meanings:
 find me a grave* man. Damn both your families! [to Romeo] Why did you 1 serious and 2 the hole in the ground
 where you put dead people. Mercutio
 stand between us? I was hurt under your arm. knows he will die and is making a joke
 about it.
Romeo: I thought it was the best thing to do.
Mercutio: [Crying out with pain] Get me into someone’s house, Benvolio. 2
 worms small animals with no legs or
 Damn both your families! They have made me into worms’2 meat. bones that live under the ground and eat
 things they find there
[Exit Benvolio, holding Mercutio] 3
 furious very angry
Romeo: [Falling onto his knees, upset] This gentleman is one of the Prince’s 4
 exile send away to another place
 own family, and my great friend. He has been terribly wounded, and all
 for me. All because Tybalt spoke against me – Tybalt who just an hour
 ago became my cousin. Oh sweet Juliet, your beauty has made me
 weak. It has softened my brave spirit.
[Enter Benvolio]
Benvolio: [Upset] Oh Romeo, brave Mercutio is dead.
Romeo: This is a black day, and there will be more black days to come. This
 is just the beginning of the unhappiness that other days will bring to an end.
[Enter Tybalt]
Benvolio: Here comes the furious3 Tybalt, back again.
Romeo: Well, now I throw off my gentleness! I am full of fiery anger now!
 [to Tybalt] Tybalt, you called me a villain earlier. Take that back! Either
 you, or I, or both of us will die with Mercutio.
[They fight. Tybalt falls to the ground, wounded. Romeo stands shocked, not
knowing what to do]
Benvolio: Go, Romeo, run away! Tybalt is dead! The Prince will have you
 killed if he finds you. Go! Go!
[Exit Romeo]
[Enter Prince, Montague, Capulet and their wives]
Prince: [Angrily] Who started this hateful fight?
Benvolio: I can tell you everything, my lord. [Points to Tybalt’s body] This
 man, who was killed by young Romeo, killed brave Mercutio.
Lady Capulet: [Falling crying upon Tybalt’s body] Tybalt, my nephew, my
 brother’s child! [to the Prince] Oh, Prince, a member of my family has
 died. And a Montague must die for this. Romeo killed Tybalt. Romeo
 must not live.
Prince: Romeo killed Tybalt, Tybalt killed Mercutio. So who pays now for
 dear Mercutio’s blood?
Montague: Not Romeo, Prince. He was Mercutio’s friend. Tybalt should
 have been punished, and Romeo has punished him for us.
Prince: And for what he did, I exile4 him from Verona at once. [Lady
 Montague cries out, shocked] I too have an interest in this bloody fight
 between you. A member of my family* died here today. And so I shall * Mercutio was related to the Prince.
 give you a hard punishment that will make you all sorry for my loss.
 Don’t ask me to change my mind. I shall not listen to tears or prayers.
 Romeo must go from this town. If he is found here, he will die.
 Romeo and Juliet 51');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'mercutio oh it is enough it will do ask for me tomorrow and you will grave has two meanings find me a grave man damn both your families to romeo why did you 1 serious and 2 the hole in the ground where you put dead people mercutio stand between us i was hurt under your arm knows he will die and is making a joke about it romeo i thought it was the best thing to do mercutio crying out with pain get me into someone s house benvolio 2 worms small animals with no legs or damn both your families they have made me into worms 2 meat bones that live under the ground and eat things they find there exit benvolio holding mercutio 3 furious very angry romeo falling onto his knees upset this gentleman is one of the prince s 4 exile send away to another place own family and my great friend he has been terribly wounded and all for me all because tybalt spoke against me tybalt who just an hour ago became my cousin oh sweet juliet your beauty has made me weak it has softened my brave spirit enter benvolio benvolio upset oh romeo brave mercutio is dead romeo this is a black day and there will be more black days to come this is just the beginning of the unhappiness that other days will bring to an end enter tybalt benvolio here comes the furious3 tybalt back again romeo well now i throw off my gentleness i am full of fiery anger now to tybalt tybalt you called me a villain earlier take that back either you or i or both of us will die with mercutio they fight tybalt falls to the ground wounded romeo stands shocked not knowing what to do benvolio go romeo run away tybalt is dead the prince will have you killed if he finds you go go exit romeo enter prince montague capulet and their wives prince angrily who started this hateful fight benvolio i can tell you everything my lord points to tybalt s body this man who was killed by young romeo killed brave mercutio lady capulet falling crying upon tybalt s body tybalt my nephew my brother s child to the prince oh prince a member of my family has died and a montague must die for this romeo killed tybalt romeo must not live prince romeo killed tybalt tybalt killed mercutio so who pays now for dear mercutio s blood montague not romeo prince he was mercutio s friend tybalt should have been punished and romeo has punished him for us prince and for what he did i exile4 him from verona at once lady montague cries out shocked i too have an interest in this bloody fight between you a member of my family died here today and so i shall mercutio was related to the prince give you a hard punishment that will make you all sorry for my loss don t ask me to change my mind i shall not listen to tears or prayers romeo must go from this town if he is found here he will die romeo and juliet 51');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 52, '5
 A desperate plan is something so Extract 5 (Act 4, Scene 1)
 dangerous that you only think about
 doing it when there is no other hope. Juliet: Oh Friar, tell me how I can stop this marriage. Or if you can’t help
 6
 pale without colour
 me, let me use this knife to end it all. [Takes out a knife] God joined
 7
 tomb large room where members of
 rich families are put after they die my heart and Romeo’s. You joined our hands in marriage. And I would
 8
 fair beautiful rather kill my hand and my heart than give them to another man.
 9
 maids servants Friar Laurence: Wait, daughter. I have thought of something. It is a
 desperate5 thing to do. You say that you would rather kill yourself than
 marry Count Paris. In that case, you are probably strong enough to try
 something that is a little like death. If you are brave enough to do it, I
 shall tell you how.
 Juliet: Oh, tell me to jump off the highest wall, or to sit in a bed of snakes.
 Tie me up with roaring bears, or tell me to lie with a dead man in his
 new-made grave. Before, I was frightened just to hear about such
 things. But now I would do them without any fear, so that I can be a
 faithful wife to my sweet love.
 Friar Laurence: Well, then, go home and tell your father that you will marry
 Paris. It is Wednesday tomorrow. Make sure that you are alone in your
 room tomorrow night – don’t let your Nurse stay with you. Take this bottle
 with you. [He takes out a bottle of liquid] And when you are in bed, drink
 the mixture. It will run through your body and make you cold and sleepy.
 It will seem as if you have stopped breathing. Your lips and cheeks will
 go pale6 and your body will go cold and hard. When Paris comes to wake
 you up on the morning of your marriage, he will think you are dead. And
 then you will be carried to the Capulets’ tomb7, dressed in your best
 clothes, like a dead person. But when everyone has left, you will wake
 up, feeling as if you have had a lovely sleep. And Romeo and I will be
 waiting there for you. I shall write to him now and tell him what we are
 * Mantua is a town not far from Verona. doing. That same night, he will take you away to Mantua*. If you are not
 Friar Laurence knows this is where
 Romeo has gone. too frightened to do this, it will free you from this marriage to Paris.
 Juliet: [Putting her hand out for the bottle, excited] Give it to me! Give it to
 me! Don’t talk to me about being frightened!
 Friar Laurence: Here you are. [He gives her the bottle] Off you go! Be
 brave, and I hope that this plan will be successful.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 a desperate plan is something so extract 5 act 4 scene 1 dangerous that you only think about doing it when there is no other hope juliet oh friar tell me how i can stop this marriage or if you can t help 6 pale without colour me let me use this knife to end it all takes out a knife god joined 7 tomb large room where members of rich families are put after they die my heart and romeo s you joined our hands in marriage and i would 8 fair beautiful rather kill my hand and my heart than give them to another man 9 maids servants friar laurence wait daughter i have thought of something it is a desperate5 thing to do you say that you would rather kill yourself than marry count paris in that case you are probably strong enough to try something that is a little like death if you are brave enough to do it i shall tell you how juliet oh tell me to jump off the highest wall or to sit in a bed of snakes tie me up with roaring bears or tell me to lie with a dead man in his new made grave before i was frightened just to hear about such things but now i would do them without any fear so that i can be a faithful wife to my sweet love friar laurence well then go home and tell your father that you will marry paris it is wednesday tomorrow make sure that you are alone in your room tomorrow night don t let your nurse stay with you take this bottle with you he takes out a bottle of liquid and when you are in bed drink the mixture it will run through your body and make you cold and sleepy it will seem as if you have stopped breathing your lips and cheeks will go pale6 and your body will go cold and hard when paris comes to wake you up on the morning of your marriage he will think you are dead and then you will be carried to the capulets tomb7 dressed in your best clothes like a dead person but when everyone has left you will wake up feeling as if you have had a lovely sleep and romeo and i will be waiting there for you i shall write to him now and tell him what we are mantua is a town not far from verona doing that same night he will take you away to mantua if you are not friar laurence knows this is where romeo has gone too frightened to do this it will free you from this marriage to paris juliet putting her hand out for the bottle excited give it to me give it to me don t talk to me about being frightened friar laurence here you are he gives her the bottle off you go be brave and i hope that this plan will be successful');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 52, 'Extract 6 (Act 5, Scene 3)
 Romeo: Oh my love, my wife. Death may have taken away your sweet
 breath, but it has not taken away your beauty. I can still see beauty in
 the redness of your lips and cheeks. Pale Death has not covered you yet.
 [Sees Tybalt’s body lying next to Juliet] There lies Tybalt. What more can I
 * Whose hand is he referring to? do for you, but kill the hand* that cut off your youth? Forgive me, cousin.
 [Takes Juliet’s hand] Oh dear Juliet, why are you still so fair8? Is Death
 keeping you here in the dark to be his lover? I will stay with you for ever in
 this house of night. Here will I stay, with the worms that are your maids9.
 * The idea that a person’s future or fate My body is tired of life. I want to shake off the unlucky stars* that hang
 is in the stars is a common one in poetry.
 around my neck. Eyes, look for the last time. Arms, hold your love for
52 Romeo and Juliet');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'extract 6 act 5 scene 3 romeo oh my love my wife death may have taken away your sweet breath but it has not taken away your beauty i can still see beauty in the redness of your lips and cheeks pale death has not covered you yet sees tybalt s body lying next to juliet there lies tybalt what more can i whose hand is he referring to do for you but kill the hand that cut off your youth forgive me cousin takes juliet s hand oh dear juliet why are you still so fair8 is death keeping you here in the dark to be his lover i will stay with you for ever in this house of night here will i stay with the worms that are your maids9 the idea that a person s future or fate my body is tired of life i want to shake off the unlucky stars that hang is in the stars is a common one in poetry around my neck eyes look for the last time arms hold your love for 52 romeo and juliet');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 53, 'Literature
the last time! [He takes Juliet in his arms] And lips, you doors of breath, 10
 statue an image of a person, usually
 make your promise to Death. [He takes out the bottle of poison] Come, large and made of stone or metal
poison, take this tired little boat* and throw it onto the rocks. Here’s to
 my love! [He drinks the poison] * What is Romeo referring to as a ‘tired
 little boat’?
Extract 7 (Act 5, Scene 3)
Juliet: What’s this? A bottle in my true love’s hand? [She takes the bottle
 of poison from Romeo’s hand and smells it] Poison, I see, has brought
 him to his end. [Holds the bottle up and sees that it is empty] Oh, you
 have drunk it all, and not left a * Why does she say that a drop of poison
 would be ‘friendly’?
 friendly drop* to help me too. [She
 hears a noise] Someone is coming!
 Then I shall be quick. [Sees Romeo’s
 knife and takes it out] Oh happy
 knife, this is where you will stay
 now. [Holds it against her heart]
 Stay there, and let me die.
 [Stabs herself and falls to
 the ground]');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'literature the last time he takes juliet in his arms and lips you doors of breath 10 statue an image of a person usually make your promise to death he takes out the bottle of poison come large and made of stone or metal poison take this tired little boat and throw it onto the rocks here s to my love he drinks the poison what is romeo referring to as a tired little boat extract 7 act 5 scene 3 juliet what s this a bottle in my true love s hand she takes the bottle of poison from romeo s hand and smells it poison i see has brought him to his end holds the bottle up and sees that it is empty oh you have drunk it all and not left a why does she say that a drop of poison would be friendly friendly drop to help me too she hears a noise someone is coming then i shall be quick sees romeo s knife and takes it out oh happy knife this is where you will stay now holds it against her heart stay there and let me die stabs herself and falls to the ground');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 53, 'Extract 8 (Act 5, Scene 3)
Prince Escalus: Capulet, Montague, see how your hate for each other has
 been punished. Love has killed your own children. And because I let this
 argument go on, I have lost my people too. We have all been punished.
Capulet: Oh, brother Montague, give me your hand. All I can ask you for is
 your hand in friendship.
Montague: [Taking his hand] But I shall give you more. I will put up a
 golden statue10 of your daughter. While Verona stands, nothing will be
 more precious than true and faithful Juliet.
Capulet: Romeo will be just as precious. I shall put a statue of him next
 to his lady. And they will stand there – Romeo and Juliet, who died
 because of our long argument.
Prince Escalus: Morning has brought with it a sad peace. The sun is too
 full of sorrow to shine. Go and we will talk more about these sad things.
 Some will be forgiven, and some will be punished. There has never been
 a sadder story than this story of Juliet and her Romeo.
Romeo and Juliet 53');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'extract 8 act 5 scene 3 prince escalus capulet montague see how your hate for each other has been punished love has killed your own children and because i let this argument go on i have lost my people too we have all been punished capulet oh brother montague give me your hand all i can ask you for is your hand in friendship montague taking his hand but i shall give you more i will put up a golden statue10 of your daughter while verona stands nothing will be more precious than true and faithful juliet capulet romeo will be just as precious i shall put a statue of him next to his lady and they will stand there romeo and juliet who died because of our long argument prince escalus morning has brought with it a sad peace the sun is too full of sorrow to shine go and we will talk more about these sad things some will be forgiven and some will be punished there has never been a sadder story than this story of juliet and her romeo romeo and juliet 53');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 54, 'PROGRESS TEST 2 (UNITS 4–6) Progress test 2 Period 1
Reading 1
 1 Read the text about leadership. Then complete the summary below with words or phrases
 from the text. Do not use more than three words in each gap.
What makes a good leader? In modern theory the personal qualities that are needed can change in different
 situations. There isn’t one single type of person that makes a good leader in every situation.
A common theme of films and stories is the way relationships between people change in a difficult or
 dangerous situation. Often, a group of people has been involved in some disaster, and the interest is in seeing
 which one has leadership qualities. Usually it isn’t the person who had a prominent position in normal life. The
 true leader may be someone with practical skills, or perhaps someone who can keep the group inspired and
 motivated.
So what is needed is not just one style of leadership, but the ability to change between different styles.
 Sometimes you may need to be strong and tell people what to do, but at other times you will have to treat
 people in a more diplomatic way and make compromises.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 units 4 6 progress test 2 period 1 reading 1 1 read the text about leadership then complete the summary below with words or phrases from the text do not use more than three words in each gap what makes a good leader in modern theory the personal qualities that are needed can change in different situations there isn t one single type of person that makes a good leader in every situation a common theme of films and stories is the way relationships between people change in a difficult or dangerous situation often a group of people has been involved in some disaster and the interest is in seeing which one has leadership qualities usually it isn t the person who had a prominent position in normal life the true leader may be someone with practical skills or perhaps someone who can keep the group inspired and motivated so what is needed is not just one style of leadership but the ability to change between different styles sometimes you may need to be strong and tell people what to do but at other times you will have to treat people in a more diplomatic way and make compromises');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 54, 'A good example of this is someone that most people would agree was a great leader: Nelson Mandela. He was
 originally a lawyer before deciding to join the African National Congress in their struggle for black people’s
 freedom in South Africa. He had strong beliefs and was put in prison by the government because of these
 beliefs. While he was there, he became a symbol of the struggle. He was a leader even though he was unable to
 communicate with his followers.
However, when the time came to build bridges, he showed that he was able to do that too. He had secret
 discussions with the government, who realised it was impossible for things to stay as they were. This led to his
 release from prison and the country’s first truly democratic elections. The ANC won these, and Mandela became
 President. He had moved from being a symbol to a world leader.
According to (1) , good leaders need to change their approach,
 depending on what the (2) is. For example, in films where
 people are in difficult situations, the one who becomes leader isn’t normally the one who used
 to have the most (3) . Instead, it is someone who knows
 about practical things or can make the others (4) . Some
 situations need strong leadership, others the ability to (5) .
 A good example is Nelson Mandela. While in prison, he was cut off from his followers, but he was
 still a (6) to them. After (7) ,
 he came to an agreement with the government. He was released and later became President.
54');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'a good example of this is someone that most people would agree was a great leader nelson mandela he was originally a lawyer before deciding to join the african national congress in their struggle for black people s freedom in south africa he had strong beliefs and was put in prison by the government because of these beliefs while he was there he became a symbol of the struggle he was a leader even though he was unable to communicate with his followers however when the time came to build bridges he showed that he was able to do that too he had secret discussions with the government who realised it was impossible for things to stay as they were this led to his release from prison and the country s first truly democratic elections the anc won these and mandela became president he had moved from being a symbol to a world leader according to 1 good leaders need to change their approach depending on what the 2 is for example in films where people are in difficult situations the one who becomes leader isn t normally the one who used to have the most 3 instead it is someone who knows about practical things or can make the others 4 some situations need strong leadership others the ability to 5 a good example is nelson mandela while in prison he was cut off from his followers but he was still a 6 to them after 7 he came to an agreement with the government he was released and later became president 54');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 55, 'Progress test 2 Period 1
2 Answer the questions.
 1 What does the writer say makes disaster films interesting?
 2 When strong leadership is not needed, how should good leaders deal with others?
 3 What could Nelson Mandela not do when he was in prison?
 4 What did his discussions with the government show that he could do?
 15 marks
Reading 2
1 Read the two letters to a newspaper. Then answer the questions.
 1 Which writer has a child who is not interested in sport?
 2 Which writer compares sport to life in general?
 3 Which writer says that competition is normal in sport?
 4 Which writer thinks sport is not the only way to experience competition?
A
 Your report about the recent survey into sport in
 schools was interesting. It seems that over 60% of the
 pupils in the study said they would be happy to see the
 competitive part of sports removed, whereas nearly
 90% of adults said that experiencing victory and defeat
 in sport was important to a child’s development. B');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 1 2 answer the questions 1 what does the writer say makes disaster films interesting 2 when strong leadership is not needed how should good leaders deal with others 3 what could nelson mandela not do when he was in prison 4 what did his discussions with the government show that he could do 15 marks reading 2 1 read the two letters to a newspaper then answer the questions 1 which writer has a child who is not interested in sport 2 which writer compares sport to life in general 3 which writer says that competition is normal in sport 4 which writer thinks sport is not the only way to experience competition a your report about the recent survey into sport in schools was interesting it seems that over 60 of the pupils in the study said they would be happy to see the competitive part of sports removed whereas nearly 90 of adults said that experiencing victory and defeat in sport was important to a child s development b');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 55, 'This certainly reflects my experience as a parent. When
 I watch school sports, there are always some parents I’m writing to comment on the late
 st
 shouting and screaming at their children to do better. recommendation that schools sho
 uld put
 less emphasis on the competitive
 Most of the children, meanwhile, look as if they’re nature of
 sport. I don’t see how this can be
 only there because they have to be. My own daughter done, as all
 the best sports naturally involve
 is not very good at sport, and to be honest she doesn’t trying your
 best to win. The possibility of win
 see the point of it. But that doesn’t mean she can’t be ning is what
 motivates people to do bet ter, in
 competitive in other areas, like academic achievement. life as well
 as in sport. It’s interesting to noti
 ce that the
 If the aim of school sport is to get all children to enjoy complaints about how unfair com
 petitive
 physica l exercise, this would be achieved better by sport is always come from those
 who aren’t
 removing competition. They can get their experience very good at it.
 of winning and losing elsewhere. Competition is a natural par t of
 life, and
 preparing for it is an important par
 t of
 education. It’s a competitive wor
 ld, and
 students need to realise it. If they
 leave
 school thinking that it’s not importa
 nt to be
 bet ter than others, they’re not like
 ly to do
 very well in it.
55');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'this certainly reflects my experience as a parent when i watch school sports there are always some parents i m writing to comment on the late st shouting and screaming at their children to do better recommendation that schools sho uld put less emphasis on the competitive most of the children meanwhile look as if they re nature of sport i don t see how this can be only there because they have to be my own daughter done as all the best sports naturally involve is not very good at sport and to be honest she doesn t trying your best to win the possibility of win see the point of it but that doesn t mean she can t be ning is what motivates people to do bet ter in competitive in other areas like academic achievement life as well as in sport it s interesting to noti ce that the if the aim of school sport is to get all children to enjoy complaints about how unfair com petitive physica l exercise this would be achieved better by sport is always come from those who aren t removing competition they can get their experience very good at it of winning and losing elsewhere competition is a natural par t of life and preparing for it is an important par t of education it s a competitive wor ld and students need to realise it if they leave school thinking that it s not importa nt to be bet ter than others they re not like ly to do very well in it 55');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 56, 'Progress test 2 Period 1
2 Decide whether the statements are TRUE or FALSE.
 Letter A
 1 There was only a small difference between the views of young people and adults in the survey.
 TRUE   FALSE
 2 Parents often behave badly at school sports events.
 TRUE   FALSE
 3 The writer says that academic success is more important than success in sport.
 TRUE   FALSE
 Letter B
 4 It is doubtful whether competition can be removed from sport.
 TRUE   FALSE
 5 One reason why people don’t like competition in sport is because they don’t win.
 TRUE   FALSE
 6 Students can still succeed even if they don’t experience competition at school.
 TRUE   FALSE
 10 marks
Vocabulary
 1 Replace the underlined parts of the sentences with the words in the box.
 dismiss justice wealth otherwise excessive
1 I think the amount of money they are asking for is too much.
2 We need to go faster; if not, we won’t get there in time.
3 Your aim in life should be happiness rather than being rich.
4 You may not agree, but you can’t just say her opinion has no value.
5 The aim is to achieve fairness for everyone who has lost money.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 1 2 decide whether the statements are true or false letter a 1 there was only a small difference between the views of young people and adults in the survey true false 2 parents often behave badly at school sports events true false 3 the writer says that academic success is more important than success in sport true false letter b 4 it is doubtful whether competition can be removed from sport true false 5 one reason why people don t like competition in sport is because they don t win true false 6 students can still succeed even if they don t experience competition at school true false 10 marks vocabulary 1 replace the underlined parts of the sentences with the words in the box dismiss justice wealth otherwise excessive 1 i think the amount of money they are asking for is too much 2 we need to go faster if not we won t get there in time 3 your aim in life should be happiness rather than being rich 4 you may not agree but you can t just say her opinion has no value 5 the aim is to achieve fairness for everyone who has lost money');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 56, '2 Circle the correct word to complete the sentences.
 1 Generally speaking / saying, graduates get better jobs than non-graduates.
 2 It’s a bit complicated but, said / put simply, the idea wasn’t working properly.
 3 We started walking faster and before minutes / long we arrived home.
 4 The aim of the talks is to build bridges / connections between the two sides.
 5 The company has been losing money for some time, but now it seems the tide
 has changed / turned at last.
 10 marks
56');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 circle the correct word to complete the sentences 1 generally speaking saying graduates get better jobs than non graduates 2 it s a bit complicated but said put simply the idea wasn t working properly 3 we started walking faster and before minutes long we arrived home 4 the aim of the talks is to build bridges connections between the two sides 5 the company has been losing money for some time but now it seems the tide has changed turned at last 10 marks 56');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 57, 'Progress test 2 Period 2
Writing
1 Write an essay about someone that you believe is a great leader. The person can be in any
 field, for example politics, business or sport, but do not choose Nelson Mandela.
Include the following in your essay:
▸ Some information about the person’s life
▸ What the person achieved
▸ What makes this person a great leader
▸ Why the person is important
▸ Your personal view of the person
 10 marks
Literature
1 Answer the questions.
 1 Who kills these two people?
 Mercutio  Tybalt
 2 What punishment does the Prince give to Romeo?
 3 Why does Romeo not know about Friar Laurence’s plan?
 4 What do the two families decide to do at the end of the play?
2 Explain the things that make it difficult for Romeo and Juliet to continue as lovers.
3 Say how Friar Laurence is important to what happens in the story.
15 marks
57');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 2 writing 1 write an essay about someone that you believe is a great leader the person can be in any field for example politics business or sport but do not choose nelson mandela include the following in your essay some information about the person s life what the person achieved what makes this person a great leader why the person is important your personal view of the person 10 marks literature 1 answer the questions 1 who kills these two people mercutio tybalt 2 what punishment does the prince give to romeo 3 why does romeo not know about friar laurence s plan 4 what do the two families decide to do at the end of the play 2 explain the things that make it difficult for romeo and juliet to continue as lovers 3 say how friar laurence is important to what happens in the story 15 marks 57');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 58, 'Wordlist
 Note: the words from each unit are in alphabetical
 Unit 3
 order, not the order that they appear in the unit.
 connotation (noun)
 Unit 1 currency (noun)
 associate (verb) entire (adjective)
 coincide (verb) far from (preposition phrase)
 drop (verb = fall) key (adjective)
 enthusiasm (noun) linked (adjective)
 gratitude (noun) manufactured (adjective)
 in commemoration of (preposition phrase) raw materials (noun phrase)
 in favour of (preposition phrase) stock exchange (noun phrase)
 in praise of (preposition phrase) take place (verb phrase)
 joint (adjective) term (noun)
 lunar (adjective) to see the point (verb phrase)
 make it (verb phrase = succeed) transform (verb)
 mark (verb) underestimate (verb)
 occasion (noun) vast (adjective)
 optimistic (adjective) widely (adverb)
 owe (verb)
 reflect (verb) Unit 4
 stick to (verb phrase = not change your mind) addiction (noun)
 symbol (noun) / symbolise (verb) associated (adjective)
 take up (phrasal verb) barter (verb)
 troupe (noun) bonus (noun)
 competitive (adjective)
 Unit 2 controversial (adjective)
 common purpose (noun phrase) decline (verb)
 cut off (phrasal verb) divide (noun)
 deliberately (adverb) donate (verb)
 fit in (phrasal verb) elsewhere (adverb)
 grow out of (phrasal verb) excessive (adjective)
 idiom (noun) fund (noun or verb)
 implication (noun) otherwise (linking word)
 leave out (phrasal verb) peak (verb)
 lifestyle (noun) prediction (noun)
 lone individual (noun phrase) proposal (noun)
 more than likely (adverb phrase) represent (verb)
 outstanding (adjective) socialise (verb)
 process (noun) talent (noun)
 rare (adjective) value (noun) / valuable (adjective)
 stand out (phrasal verb) wealth (noun)
 turn up (phrasal verb)
 undesirable (adjective) Unit 5
 unquestionably (adverb) apply (verb)
 wool (noun) blame (verb)
 worthless (adjective) deal in (phrasal verb)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'wordlist note the words from each unit are in alphabetical unit 3 order not the order that they appear in the unit connotation noun unit 1 currency noun associate verb entire adjective coincide verb far from preposition phrase drop verb fall key adjective enthusiasm noun linked adjective gratitude noun manufactured adjective in commemoration of preposition phrase raw materials noun phrase in favour of preposition phrase stock exchange noun phrase in praise of preposition phrase take place verb phrase joint adjective term noun lunar adjective to see the point verb phrase make it verb phrase succeed transform verb mark verb underestimate verb occasion noun vast adjective optimistic adjective widely adverb owe verb reflect verb unit 4 stick to verb phrase not change your mind addiction noun symbol noun symbolise verb associated adjective take up phrasal verb barter verb troupe noun bonus noun competitive adjective unit 2 controversial adjective common purpose noun phrase decline verb cut off phrasal verb divide noun deliberately adverb donate verb fit in phrasal verb elsewhere adverb grow out of phrasal verb excessive adjective idiom noun fund noun or verb implication noun otherwise linking word leave out phrasal verb peak verb lifestyle noun prediction noun lone individual noun phrase proposal noun more than likely adverb phrase represent verb outstanding adjective socialise verb process noun talent noun rare adjective value noun valuable adjective stand out phrasal verb wealth noun turn up phrasal verb undesirable adjective unit 5 unquestionably adverb apply verb wool noun blame verb worthless adjective deal in phrasal verb');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 59, 'Wordlist
dismiss (verb)
doubt (verb = not trust or believe)
give way to (phrasal verb)
inspiration (verb)
keep / lose your head (verb phrases)
make allowance(s) for (verb phrase)
pick (verb = choose)
potential (noun)
recall (verb)
recommendation (noun)
treat (verb)
vital (adjective)
Unit 6
cause (noun)
compromise (noun)
constant (adjective)
diplomatic (adjective)
displaced (adjective)
equality (noun)
founded (on) (adjective)
immigrant (noun)
insistent (adjective)
inspire (verb)
intellectual (noun)
issue (noun)
justice (noun)
late (adjective = no longer alive)
motivated (adjective)
prominent (adjective)
reassure (verb)
representative (noun)
ring out (phrasal verb)
scale (noun)
setback (noun)
status (noun)
struggle (noun)
upgrade (verb)
59');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'wordlist dismiss verb doubt verb not trust or believe give way to phrasal verb inspiration verb keep lose your head verb phrases make allowance s for verb phrase pick verb choose potential noun recall verb recommendation noun treat verb vital adjective unit 6 cause noun compromise noun constant adjective diplomatic adjective displaced adjective equality noun founded on adjective immigrant noun insistent adjective inspire verb intellectual noun issue noun justice noun late adjective no longer alive motivated adjective prominent adjective reassure verb representative noun ring out phrasal verb scale noun setback noun status noun struggle noun upgrade verb 59');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 60, 'Writing samples
 Formal and informal style
 The table below shows the main differences between formal and informal language. These are not rules, but
 general guidelines. For example, it is not impossible to use active sentences in formal language, or relative
 clauses in informal language.
OFTEN FOUND IN INFORMAL LANGUAGE OFTEN FOUND IN FORMAL LANGUAGE
 personal greetings, etc. impersonal forms of address
 general, everyday words and phrases technical words and phrases
 short sentences joined with and, but, etc. longer sentences with relative clauses
 contractions (e.g. I’ve) full verb forms (e.g. We are)
 active form of verbs passive form of verbs
Compare the styles of the two examples below.
1 Informal letter / email 2 Formal letter / email');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples formal and informal style the table below shows the main differences between formal and informal language these are not rules but general guidelines for example it is not impossible to use active sentences in formal language or relative clauses in informal language often found in informal language often found in formal language personal greetings etc impersonal forms of address general everyday words and phrases technical words and phrases short sentences joined with and but etc longer sentences with relative clauses contractions e g i ve full verb forms e g we are active form of verbs passive form of verbs compare the styles of the two examples below 1 informal letter email 2 formal letter email');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 60, 'Hi Dear Mrs Kelani
 I’m thinking of maybe putting together a I have been given your name as the correct
 cultural weekend in the town this summer. person to contact regarding funding for
 We haven’t sorted out the details yet, but community events. I am considering the
 first I want to try and get some help with the possibility of arranging a cultural weekend
 money. Don’t worry, I’m not asking you for in the town this summer and I would like
 money! I’ve heard that the local government some information about whether any funding
 has a store of money that they sometimes give is available.
 to this kind of thing, and I think you might
 We have not yet finalised the details of the
 know the name and contact details of the
 event, so this is a preliminary enquiry.
 person I need to write to.
 I can be contacted at the above address or
 If so, can you let me know? Thanks a lot. I’m
 email address. Thank you in advance for your
 looking forward to your answer.
 attention. I look forward to hearing from you.
 All the best,
 Yours sincerely,');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'hi dear mrs kelani i m thinking of maybe putting together a i have been given your name as the correct cultural weekend in the town this summer person to contact regarding funding for we haven t sorted out the details yet but community events i am considering the first i want to try and get some help with the possibility of arranging a cultural weekend money don t worry i m not asking you for in the town this summer and i would like money i ve heard that the local government some information about whether any funding has a store of money that they sometimes give is available to this kind of thing and i think you might we have not yet finalised the details of the know the name and contact details of the event so this is a preliminary enquiry person i need to write to i can be contacted at the above address or if so can you let me know thanks a lot i m email address thank you in advance for your looking forward to your answer attention i look forward to hearing from you all the best yours sincerely');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 60, 'Techniques for persuading
 One way of persuading people of your opinion is by asking rhetorical questions. These are questions that
 make a point and don’t expect an answer. For example:
 He’s one of the most successful leaders ever. Did he achieve that by accident?
 You just have to keep trying until you succeed. Did I ever say success would be easy?
 Our supporters believe we can win. Are we going to let them all down?
 I just want to be free to make my own decisions. Is that such a difficult idea to understand?
60');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'techniques for persuading one way of persuading people of your opinion is by asking rhetorical questions these are questions that make a point and don t expect an answer for example he s one of the most successful leaders ever did he achieve that by accident you just have to keep trying until you succeed did i ever say success would be easy our supporters believe we can win are we going to let them all down i just want to be free to make my own decisions is that such a difficult idea to understand 60');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 61, 'Writing samples
Another common persuasive technique is to use concession. This means accepting part of the opposite
argument before presenting your own opinion or idea. For example:
Obviously / Of course we can’t return to the past, but we can still learn from it.
They may not be the worst team in the competition, but it’s very unlikely that they’ll win it.
While I agree with most of the writer’s points, I think there is a fault in the basic argument.
Joining information in sentences
The examples below show the four main ways of joining information in sentences.
1 New Year is a time for families to get together and people often travel long distances to be with their families
 [Two clauses joined with a conjunction]
2 It can last as long as two weeks, starting on the first day of the month.
 [A clause plus an -ing phrase]
3 Another custom, which is less popular now, is ‘first-footing’.
 [A main clause with a relative clause]
4 To help you succeed, you need to include other people.
 [A clause plus an infinitive phrase]
Paragraph structure
There are different ways to organise a paragraph, but the examples below (from an essay on globalisation) are
simple and clear.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples another common persuasive technique is to use concession this means accepting part of the opposite argument before presenting your own opinion or idea for example obviously of course we can t return to the past but we can still learn from it they may not be the worst team in the competition but it s very unlikely that they ll win it while i agree with most of the writer s points i think there is a fault in the basic argument joining information in sentences the examples below show the four main ways of joining information in sentences 1 new year is a time for families to get together and people often travel long distances to be with their families two clauses joined with a conjunction 2 it can last as long as two weeks starting on the first day of the month a clause plus an ing phrase 3 another custom which is less popular now is first footing a main clause with a relative clause 4 to help you succeed you need to include other people a clause plus an infinitive phrase paragraph structure there are different ways to organise a paragraph but the examples below from an essay on globalisation are simple and clear');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 61, 'Introduction
 This sentence gives the main idea of
 the paragraph and is sometimes called
 Globalisation is a complex idea, so before discussing this question, it is the topic sentence. It is often, but not
 always, the first sentence.
 first necessary to make clear what we mean by it. One simple definition is
 that globalisation describes the ways in which, thanks to developments in The second sentence extends the idea
 in the topic sentence.
 technology, the world has changed very quickly in the last forty years. As
 a result of these changes, people and countries are now more connected
 with each other than they have ever been before. It is important to
 Other sentences in the paragraph may
 understand that the effects of globalisation are not limited to the areas add more ideas or give examples of
 ideas already mentioned.
 of economics, trade and business. They are also cultural and personal. It is
 this wider definition that will be used in
 The last sentence says how you will
 this essay. approach the question and leads into
 the main part of the essay.
Paragraph from main part of essay
Supporters of globalisation point out that it has brought the world closer Topic sentence');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'introduction this sentence gives the main idea of the paragraph and is sometimes called globalisation is a complex idea so before discussing this question it is the topic sentence it is often but not always the first sentence first necessary to make clear what we mean by it one simple definition is that globalisation describes the ways in which thanks to developments in the second sentence extends the idea in the topic sentence technology the world has changed very quickly in the last forty years as a result of these changes people and countries are now more connected with each other than they have ever been before it is important to other sentences in the paragraph may understand that the effects of globalisation are not limited to the areas add more ideas or give examples of ideas already mentioned of economics trade and business they are also cultural and personal it is this wider definition that will be used in the last sentence says how you will this essay approach the question and leads into the main part of the essay paragraph from main part of essay supporters of globalisation point out that it has brought the world closer topic sentence');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 61, 'together in various ways and has increased international understanding.
 The second sentence gives a second
 It is now possible for people to watch the latest films and TV programmes idea, connected to the main one.
 from around the world, and it is much easier for new ideas to spread
 around the world. This applies to products as well as ideas. Shops and
 restaurants offer more international goods, often at very cheap prices.
61');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'together in various ways and has increased international understanding the second sentence gives a second it is now possible for people to watch the latest films and tv programmes idea connected to the main one from around the world and it is much easier for new ideas to spread around the world this applies to products as well as ideas shops and restaurants offer more international goods often at very cheap prices 61');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 62, 'Writing samples
Opinion essays
 Essay titles that ask you to give an idea, statement or quotation, can be a little more difficult to organise.
 Below is an example of a plan for a particular essay question.
 Title: There is too much money in sport nowadays: winning at any cost has become the main aim in
 many sports, and has had a negative effect on players and supporters. How far do you agree?
 Paragraph 1: Winning is not the only reason for playing sport.
 Examples of other reasons.
 Sometimes these may be as important as winning.
 Paragraph 2: The effects money has on sport.
 ‘Win at all costs’ attitude can lead to cheating (examples).
 Rich teams are able to ‘buy success’ (explain).
 Paragraph 3: Own opinion.
 Possible ways to change the situation (e.g. limit spending).
Literature essays
 Essays on literature may ask you to do one or more of the following things.
 ▸ Retell the plot (how the story develops).
 ▸ Describe one or more characters.
 ▸ Explain the main message(s) of the story / book / play.
 ▸ Focus on a particular chapter or scene and explain how it fits in the whole.
 ▸ Give your opinion of the story / book / play and/or the ideas in it.
The example below shows a plan for a specific question that includes several of the points above.
 Title: ‘Shakespeare’s Romeo and Juliet shows that romantic love is impossible in the real world.’
 Say how far you agree, focusing on the two young lovers in the title.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples opinion essays essay titles that ask you to give an idea statement or quotation can be a little more difficult to organise below is an example of a plan for a particular essay question title there is too much money in sport nowadays winning at any cost has become the main aim in many sports and has had a negative effect on players and supporters how far do you agree paragraph 1 winning is not the only reason for playing sport examples of other reasons sometimes these may be as important as winning paragraph 2 the effects money has on sport win at all costs attitude can lead to cheating examples rich teams are able to buy success explain paragraph 3 own opinion possible ways to change the situation e g limit spending literature essays essays on literature may ask you to do one or more of the following things retell the plot how the story develops describe one or more characters explain the main message s of the story book play focus on a particular chapter or scene and explain how it fits in the whole give your opinion of the story book play and or the ideas in it the example below shows a plan for a specific question that includes several of the points above title shakespeare s romeo and juliet shows that romantic love is impossible in the real world say how far you agree focusing on the two young lovers in the title');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 62, 'Paragraph 1: Introduction
 > Aims of essay: look at characters of R & J (age, attitudes, etc.); describe events in play that
 cause problems for them
 > Definitions: what is ‘romantic love’?
 what is ‘the real world’?
Paragraph 2: > Characters of R & J (young / emotional / believe love will solve all problems)
 > Examples
Paragraph 3: > ‘Real-world’ problems (2 families / fighting, e.g. Tybalt / laws of Venice)
Paragraph 4: Conclusion
 > R & J’s actions not the only possibility
 > Romantic love doesn’t need to be blind
 > Possible to make compromises with ‘real world’ and avoid tragedy
62');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'paragraph 1 introduction aims of essay look at characters of r j age attitudes etc describe events in play that cause problems for them definitions what is romantic love what is the real world paragraph 2 characters of r j young emotional believe love will solve all problems examples paragraph 3 real world problems 2 families fighting e g tybalt laws of venice paragraph 4 conclusion r j s actions not the only possibility romantic love doesn t need to be blind possible to make compromises with real world and avoid tragedy 62');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 63, 'Shakespeare and his time
The time when Shakespeare began writing is usually known as the Elizabethan period in English history,
because the queen of England was Elizabeth I. Actually, though, Shakespeare continued writing after Elizabeth
died and was even more successful after James I became king.
All over Europe, this period is known as the Renaissance (a French word meaning ‘born again’). The work of old
Greek and Roman (or classical) thinkers and writers had been rediscovered, and their ideas were followed and
developed. For example, one of the rules of old Greek plays was that the events in the play had to happen in the
same time as in real life. Shakespeare didn’t always follow these rules in his plays, but the action of Romeo and
Juliet does happen over only four or five days.
Another rule referred especially to tragedies. To be a tragedy, a play had to have a great and important person
as the main character. This person has one particular problem in his character, and the events of the play make
this problem grow out of control until it causes his death.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'shakespeare and his time the time when shakespeare began writing is usually known as the elizabethan period in english history because the queen of england was elizabeth i actually though shakespeare continued writing after elizabeth died and was even more successful after james i became king all over europe this period is known as the renaissance a french word meaning born again the work of old greek and roman or classical thinkers and writers had been rediscovered and their ideas were followed and developed for example one of the rules of old greek plays was that the events in the play had to happen in the same time as in real life shakespeare didn t always follow these rules in his plays but the action of romeo and juliet does happen over only four or five days another rule referred especially to tragedies to be a tragedy a play had to have a great and important person as the main character this person has one particular problem in his character and the events of the play make this problem grow out of control until it causes his death');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 63, 'The Complete Works of William Shakespeare
Comedy History Tragedy
All’s Well That Ends Well Henry IV, Part I Antony and Cleopatra
As You Like It Henry IV, Part II Coriolanus
The Comedy of Errors Henry V Hamlet
Cymbeline Henry VI, Part I Julius Caesar
Love’s Labours Lost Henry VI, Part II King Lear
Measure for Measure Henry VI, Part III Macbeth
The Merry Wives of Windsor Henry VIII Othello
The Merchant of Venice King John Romeo and Juliet
A Midsummer Night’s Dream Richard II Timon of Athens
Much Ado About Nothing Richard III Titus Andronicus
Pericles, Prince of Tyre
The Taming of the Shrew
The Tempest
Troilus and Cressida
Twelfth Night
Two Gentlemen of Verona
The Two Noble Kinsmen
Winter’s Tale
63');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'the complete works of william shakespeare comedy history tragedy all s well that ends well henry iv part i antony and cleopatra as you like it henry iv part ii coriolanus the comedy of errors henry v hamlet cymbeline henry vi part i julius caesar love s labours lost henry vi part ii king lear measure for measure henry vi part iii macbeth the merry wives of windsor henry viii othello the merchant of venice king john romeo and juliet a midsummer night s dream richard ii timon of athens much ado about nothing richard iii titus andronicus pericles prince of tyre the taming of the shrew the tempest troilus and cressida twelfth night two gentlemen of verona the two noble kinsmen winter s tale 63');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-rp', 64, 'Photo/Photo12/Ann Ronan Picture Library p16(br), Alamy/
Macmillan Education
 Abrizio Troiani p5(4);
4 Crinan Street
 Center for Contemporary Arab Studies/Courtesy of Center
London N1 9XW
 for Contemporary Arab Studies p90(tm);
A division of Springer Nature Limited
 Corbis/Underwood & Underwood p70(br);
 DigitalStock p25(cr);
Companies and representatives throughout the world
 Getty Images pp27, 34(tl), 70(br), Getty Images/AFP p90(tl),
Pupil’s Book 12 Reading Plus
 Getty Images/Bettmann p88, Getty Images/Jean-Christian
 Bourcart p90(tr), 58(tl), Getty Images/Cultura RF pp12(e),
ISBN 978-0-230-41588-1
 73, Getty Images/Bernard Gotfryd p88, Getty Images/
 iStockphoto/Thinkstock p8(e), Getty Images/David Milne
Text, design and illustration © Springer Nature Limited 2015
 p64, Getty Images/Photographer’s Choice RF/Tom And
Written by Steve Baxter
 Steve p12(f), Getty Images/Photodisc p12(b);
 Image Source pp4(a-bread), 34(tl);
The author has asserted their right to be identified as the
 Mastercard/Image courtesy of Mastercard p58(br);
author of this work in accordance with the Copyright,
 Photodisc pp12(d), 20, PhotoDisc/Getty Images p4(tartan);
Designs and Patents Act 1988.
 PIXTAL p34(tr);
 Rex Features/ANL p70(tm), Rex Features/Moviestore p97;
First published 2015
 Shutterstock/Granger p60, Shutterstock/wavebreakmedia
This edition published 2018
 p20;
First edition entitled English for Palestine Pupil’s Book 12
 Stockbyte p8(b);
Reading Plus published 2015 by Springer Nature Limited
 Superstock p16(tl);
 Thinkstock p4(b), Thinkstock/Getty Images/Hemera p12(c),
All rights reserved. No part of this publication may be
 Thinkstock/Getty Images/iStockphoto pp25(cl), 32(tr, c), 44,
reproduced, stored in a retrieval system, or transmitted
 58(tm, tl, bl), Thinkstock/Getty Images/iStockphoto/Irina
in any form or by any means, electronic, mechanical,
 Antonova p5(3), Thinkstock/Getty Images/iStockphoto/Jani
photocopying, recording, or otherwise, without the prior
 Bryson p12(a), Thinkstock/Getty Images/iStockphoto/Geo-
written permission of the publishers.
 grafika p4(a-coal), Thinkstock/Getty Images/
 iStockphoto/monticelllo p8(d), Thinkstock/Getty Images/
Original design by Melissa Orrom Swan
 iStockphoto/Studio EDJO p8(c), Thinkstock/Getty Images/
Page make-up by J&D Glover Ltd
 iStockphoto/Diana Taliun p4(a-salt), Thinkstock/Getty
Illustrated by Ilias Arahovitis, Judy Brown,
 Images/Zoonar RF p56.
Jorge Santillan, Martin Sanders
 These materials may contain links for third party websites.
Cover design by Macmillan Publishers Limited 2011
 We have no control over, and are not responsible for, the
Cover photograph by Norbert Sipos
 contents of such third party websites. Please use care when
Picture research by Emily Taylor and Sarah Wells
 accessing them.
 The inclusion of any specific companies, commercial
 products, trade names or otherwise does not constitute
The author and publishers would like to thank the following
 or imply its endorsement or recommendation by Springer
for permission to reproduce their photographs:
 Nature Limited.
Alamy/Ace Stock Limited p25(c), Alamy Stock Photo/
 Any views expressed in this publication are those of the
Agencja Fotograficzna Caro p37(bl), Alamy Stock Photo/
 State of Palestine and represented by the Publisher on behalf
AWM concepts p58(tl), Alamy/Beijing p34(tm), Alamy/BSIP
 of the State of Palestine.
SA p22, Alamy/dvarg p5(1), Alamy/OJO Images
 Printed and bound in Palestine
Ltd p8(a), Alamy/Ferdaus Shamim/ZUMA Wire p78,
Alamy/Jacek Lasa/Alamy Stock Photo p5(2), Alamy Stock');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'photo photo12 ann ronan picture library p16 br alamy macmillan education abrizio troiani p5 4 4 crinan street center for contemporary arab studies courtesy of center london n1 9xw for contemporary arab studies p90 tm a division of springer nature limited corbis underwood underwood p70 br digitalstock p25 cr companies and representatives throughout the world getty images pp27 34 tl 70 br getty images afp p90 tl pupil s book 12 reading plus getty images bettmann p88 getty images jean christian bourcart p90 tr 58 tl getty images cultura rf pp12 e isbn 978 0 230 41588 1 73 getty images bernard gotfryd p88 getty images istockphoto thinkstock p8 e getty images david milne text design and illustration springer nature limited 2015 p64 getty images photographer s choice rf tom and written by steve baxter steve p12 f getty images photodisc p12 b image source pp4 a bread 34 tl the author has asserted their right to be identified as the mastercard image courtesy of mastercard p58 br author of this work in accordance with the copyright photodisc pp12 d 20 photodisc getty images p4 tartan designs and patents act 1988 pixtal p34 tr rex features anl p70 tm rex features moviestore p97 first published 2015 shutterstock granger p60 shutterstock wavebreakmedia this edition published 2018 p20 first edition entitled english for palestine pupil s book 12 stockbyte p8 b reading plus published 2015 by springer nature limited superstock p16 tl thinkstock p4 b thinkstock getty images hemera p12 c all rights reserved no part of this publication may be thinkstock getty images istockphoto pp25 cl 32 tr c 44 reproduced stored in a retrieval system or transmitted 58 tm tl bl thinkstock getty images istockphoto irina in any form or by any means electronic mechanical antonova p5 3 thinkstock getty images istockphoto jani photocopying recording or otherwise without the prior bryson p12 a thinkstock getty images istockphoto geo written permission of the publishers grafika p4 a coal thinkstock getty images istockphoto monticelllo p8 d thinkstock getty images original design by melissa orrom swan istockphoto studio edjo p8 c thinkstock getty images page make up by j d glover ltd istockphoto diana taliun p4 a salt thinkstock getty illustrated by ilias arahovitis judy brown images zoonar rf p56 jorge santillan martin sanders these materials may contain links for third party websites cover design by macmillan publishers limited 2011 we have no control over and are not responsible for the cover photograph by norbert sipos contents of such third party websites please use care when picture research by emily taylor and sarah wells accessing them the inclusion of any specific companies commercial products trade names or otherwise does not constitute the author and publishers would like to thank the following or imply its endorsement or recommendation by springer for permission to reproduce their photographs nature limited alamy ace stock limited p25 c alamy stock photo any views expressed in this publication are those of the agencja fotograficzna caro p37 bl alamy stock photo state of palestine and represented by the publisher on behalf awm concepts p58 tl alamy beijing p34 tm alamy bsip of the state of palestine sa p22 alamy dvarg p5 1 alamy ojo images printed and bound in palestine ltd p8 a alamy ferdaus shamim zuma wire p78 alamy jacek lasa alamy stock photo p5 2 alamy stock');
