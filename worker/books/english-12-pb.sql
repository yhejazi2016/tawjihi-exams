DELETE FROM chunks_fts WHERE rowid IN (SELECT id FROM chunks WHERE book_id = 'english-12-pb');
DELETE FROM chunks WHERE book_id = 'english-12-pb';
INSERT OR REPLACE INTO books (id, subject, title, grade, part, pdf_url, pages) VALUES ('english-12-pb', 'english', 'English for Palestine 12 - Pupil''s Book', '12', NULL, 'https://yhejazi2016.github.io/tawjihi-exams/data/books/english-12-pb.pdf', 105);
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 1, 'State of Palestine
NEW
Ministry of Education
English
 EDITION
for
 Palestine
 PUPIL’s Book 12');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'state of palestine new ministry of education english edition for palestine pupil s book 12');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 2, 'Contents
 Unit Language and vocabulary study Integrated skills/Writing page
1 A new start Present simple / perfect Reading for gist; Reading for specific 4
 Present continuous information
 ‘Stative’ verbs Discussing interests; Discussing comfort
 be / get used to, confident, creative, excuse, zones
 factor, field, foundation course, like-minded, Hearing about university life
 on show, optional, participate (in), potential, Completing a university application form
 routine, set, stuck, zone
2 Under pressure Infinitives and -ing forms Predicting content; Identifying the main 14
 Compound noun phrases with on point; Reading for specific information;
 Reading and assessing a personal
 aware (of), convinced, disappointed, fees,
 statement
 inevitable, nowadays, persevere,
 Discussing problems and concerns
 patient / impatient, personal, point, priority,
 Hearing advice about writing personal
 revise / revision, reward
 statements
 Planning and drafting a personal statement');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'contents unit language and vocabulary study integrated skills writing page 1 a new start present simple perfect reading for gist reading for specific 4 present continuous information stative verbs discussing interests discussing comfort be get used to confident creative excuse zones factor field foundation course like minded hearing about university life on show optional participate in potential completing a university application form routine set stuck zone 2 under pressure infinitives and ing forms predicting content identifying the main 14 compound noun phrases with on point reading for specific information reading and assessing a personal aware of convinced disappointed fees statement inevitable nowadays persevere discussing problems and concerns patient impatient personal point priority hearing advice about writing personal revise revision reward statements planning and drafting a personal statement');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 2, '3 A funny thing Past tenses Reading about coincidence 24
 happened Using prefixes co- and mis- Discussing funny stories; Discussing routine
 Using time phrases and pronouns for events
 cohesion Predicting content based on pictures;
 Hearing about an interview and
 bald, catch up (with someone),
 coincidence
 coincidence, colleague, come across, error,
 Writing a story from a recount
 (un)intended, keep in touch, knowledge,
 Writing a story about a coincidence or
 mention, misunderstanding, pat,
 misunderstanding
 put (someone) up, reluctant, run into, straight,
 stranger, the latter, turn out
Progress test 1 34
4 The shrinking Modal verbs of probability and possibility Comparing texts about communication; 38
 world Future statements using will Predicting and analysing opinions;
 Other forms of the future Reading about questionnaire results
 Discussing communication in the future;
 addicted (to), border, capable, citizen, fear,
 Discussing the future
 hub, justified, motivated, network, panic,
 Hearing about a questionnaire; Using
 potential, questionnaire, remote, restrictions,
 information to complete a questionnaire
 shrink, trend, vary
 Planning, writing and conducting a
 questionnaire');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 a funny thing past tenses reading about coincidence 24 happened using prefixes co and mis discussing funny stories discussing routine using time phrases and pronouns for events cohesion predicting content based on pictures hearing about an interview and bald catch up with someone coincidence coincidence colleague come across error writing a story from a recount un intended keep in touch knowledge writing a story about a coincidence or mention misunderstanding pat misunderstanding put someone up reluctant run into straight stranger the latter turn out progress test 1 34 4 the shrinking modal verbs of probability and possibility comparing texts about communication 38 world future statements using will predicting and analysing opinions other forms of the future reading about questionnaire results discussing communication in the future addicted to border capable citizen fear discussing the future hub justified motivated network panic hearing about a questionnaire using potential questionnaire remote restrictions information to complete a questionnaire shrink trend vary planning writing and conducting a questionnaire');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 2, '5 The world of Direct and indirect questions Identifying text types and themes; Analysing 48
 work Questions tags a formal letter; Choosing a conclusion
 Negative questions Discussing dream jobs; Discussing school
 Identifying subject and object as preparation for the future
 Hearing about work experience
 charity, co-ordinated, controversial,
 Planning and writing a general enquiry letter
 employment, fantasy, job security, make a
 living, neglect, outweigh, prospects, reveal,
 stage fright, throughout, worth
2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 the world of direct and indirect questions identifying text types and themes analysing 48 work questions tags a formal letter choosing a conclusion negative questions discussing dream jobs discussing school identifying subject and object as preparation for the future hearing about work experience charity co ordinated controversial planning and writing a general enquiry letter employment fantasy job security make a living neglect outweigh prospects reveal stage fright throughout worth 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 3, 'Unit Language and vocabulary study Integrated skills/Writing page
6 In business Reporting advice and orders Reading about business; Understanding the 58
 Noun phrases made from phrasal verbs steps to start a business; Analysing a
 Causative structures business letter
 Phrases with in or on + noun Discussing a new business; Discussing how
 to be successful in business
 attempt, breakthrough, currently, distribute,
 Hearing about a business transaction
 graphic, humanitarian, lack, marketing,
 Writing a short formal email
 market share, market value, returns, run,
 sector, up market
7 Only a game? Past wishes and regrets Read about salaries in sport; Read about the 68
 should(n’t) + have + past participle Olympic Games
 Prefixes over- and under- Discussing salaries in sport; Discussing
 sports in the Olympic Games; Discussing
 amateur, astonishing, combination, criteria,
 regrets and decisions
 drop, get on (with), infuriated, judge,
 Hear about a football match; Compare an
 objective, promising, reserve, rule out,
 audio with a newspaper report
 terror, tragedy, trial
 Write a personal email; Plan and write a
 report of a sporting event
Progress test 2 78');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'unit language and vocabulary study integrated skills writing page 6 in business reporting advice and orders reading about business understanding the 58 noun phrases made from phrasal verbs steps to start a business analysing a causative structures business letter phrases with in or on noun discussing a new business discussing how to be successful in business attempt breakthrough currently distribute hearing about a business transaction graphic humanitarian lack marketing writing a short formal email market share market value returns run sector up market 7 only a game past wishes and regrets read about salaries in sport read about the 68 should n t have past participle olympic games prefixes over and under discussing salaries in sport discussing sports in the olympic games discussing amateur astonishing combination criteria regrets and decisions drop get on with infuriated judge hear about a football match compare an objective promising reserve rule out audio with a newspaper report terror tragedy trial write a personal email plan and write a report of a sporting event progress test 2 78');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 3, '8 Different places, Verbs and prepositions Reading about Palestinian culture; 82
 different ways Modal verbs with infinitives for present meanings Comparing cultures
 Past forms of modal verbs Discussing cultures and living in other
 Linking words and phrases countries; Discussing memories and the
 past; Discussing the first day of school
 accent, accustomed, cling (onto), committed,
 Hearing about someone’s first day of school
 conviction, essential, expatriate, fellow
 Writing about a memory; Writing about a
 countrymen, fluent, object (to), puzzle,
 story of a memorable event
 stubborn, unconsciously
Wordlist 93
Grammar reference 95
Writing samples 99
3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '8 different places verbs and prepositions reading about palestinian culture 82 different ways modal verbs with infinitives for present meanings comparing cultures past forms of modal verbs discussing cultures and living in other linking words and phrases countries discussing memories and the past discussing the first day of school accent accustomed cling onto committed hearing about someone s first day of school conviction essential expatriate fellow writing about a memory writing about a countrymen fluent object to puzzle story of a memorable event stubborn unconsciously wordlist 93 grammar reference 95 writing samples 99 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 4, '1
UNIT
A new start
 1 Look at the picture. Then discuss the
 question in pairs or small groups.
 The picture was taken at a college ‘Societies Fair’.
 What do you think is happening?
2 Read the email quickly. Then answer the questions.
 1 Where do you think Mahmoud is and what is he doing there?
 2 What words in the email helped you to decide? Make a list.
 3 Who do you think Mahmoud is writing to?
SEND
Hi everyone,
Well, the first week has nearly passed, with no real problems to tell you about so far. It hasn’t been
 easy though. So many things are different from what I’m used to. There’s the language, for one
 thing. As you know, I’ve been studying English for many years, but this is like being a beginner
 5 all over again. It seems as if everyone is speaking a different language from the one I studied at
 school! Still, I’m beginning to get used to hearing English all around me.
Lectures don’t start till next week, so this week has been a time of settling in: finding my way
 around, meeting people on the same course, joining clubs and societies and so on. There’s
 actually a Palestine Society (which I’ve joined of course). They have guest speakers and discussion
 10 groups, organise cultural events and even food evenings, so at least I’ll have some connection with
 home. I’ve joined two other clubs as well.
I hope you’re all well. I’ll write again soon.
Love,
Mahmoud
3 Read the email again. Then answer the questions.
 1 Has Mahmoud had any problems in his new situation?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 unit a new start 1 look at the picture then discuss the question in pairs or small groups the picture was taken at a college societies fair what do you think is happening 2 read the email quickly then answer the questions 1 where do you think mahmoud is and what is he doing there 2 what words in the email helped you to decide make a list 3 who do you think mahmoud is writing to send hi everyone well the first week has nearly passed with no real problems to tell you about so far it hasn t been easy though so many things are different from what i m used to there s the language for one thing as you know i ve been studying english for many years but this is like being a beginner 5 all over again it seems as if everyone is speaking a different language from the one i studied at school still i m beginning to get used to hearing english all around me lectures don t start till next week so this week has been a time of settling in finding my way around meeting people on the same course joining clubs and societies and so on there s actually a palestine society which i ve joined of course they have guest speakers and discussion 10 groups organise cultural events and even food evenings so at least i ll have some connection with home i ve joined two other clubs as well i hope you re all well i ll write again soon love mahmoud 3 read the email again then answer the questions 1 has mahmoud had any problems in his new situation');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 4, '2 What surprised him about the language at first?
3 Why is this better now?
4 What has he been doing so far?
5 Why has he joined the Palestine Society?
4 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 what surprised him about the language at first 3 why is this better now 4 what has he been doing so far 5 why has he joined the palestine society 4 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 5, 'Period 1 / Reading and comprehension
4 Read the notice. Then complete the tasks below.
FRESHERS’* WEEK ACTIVITIES
 Clubs and societies are more than just an optional extra – they’re
 a vital part of college life. They’re a great way to meet like-
 minded
 people and expand your interests or participate more fully in a
 field you already know. So come along to the Clubs and Societies
 Fair in the Milton Building this Wednesday. Up to a hundred
 societies will be on show, from sports and outdoor activities to
 volunteer organisations and cultural or political groups. You’re
 sure to find something to suit you. See you there!
* freshers = new students at a university or college
1 Find words or phrases in the notice that have these meanings. (They are in the same order as in the text.)
 1 not compulsory
 2 with similar attitudes
 3 take part (in)
 4 area of interest
 5 able to be seen
2 Use the words and phrases in Part 1 to complete the sentences below.
 1 There are lots of good paintings at the museum this week.
 2 I don’t know much about biology. It’s not really my .
 3 This part of the form is . You don’t have to fill it in.
 4 Luckily, I live in a shared house with people.
 5 Unfortunately, his English isn’t good enough to in academic discussions.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 4 read the notice then complete the tasks below freshers week activities clubs and societies are more than just an optional extra they re a vital part of college life they re a great way to meet like minded people and expand your interests or participate more fully in a field you already know so come along to the clubs and societies fair in the milton building this wednesday up to a hundred societies will be on show from sports and outdoor activities to volunteer organisations and cultural or political groups you re sure to find something to suit you see you there freshers new students at a university or college 1 find words or phrases in the notice that have these meanings they are in the same order as in the text 1 not compulsory 2 with similar attitudes 3 take part in 4 area of interest 5 able to be seen 2 use the words and phrases in part 1 to complete the sentences below 1 there are lots of good paintings at the museum this week 2 i don t know much about biology it s not really my 3 this part of the form is you don t have to fill it in 4 luckily i live in a shared house with people 5 unfortunately his english isn t good enough to in academic discussions');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 5, '5 Work in pairs or small groups. Discuss which of these
 societies you might be interested in joining, and why.
 ▸ the Chess Club
 ▸ the Film Society
 ▸ the Poetry Society
 ▸ the Mountain-climbing Club
 ▸ the Green Party (environmental organisation)
I’d like to join the Poetry
 Society because I’ve
 always loved poetry. I’m more interested in the
 environment, so I might
 join the Green Party.
Unit 1 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 work in pairs or small groups discuss which of these societies you might be interested in joining and why the chess club the film society the poetry society the mountain climbing club the green party environmental organisation i d like to join the poetry society because i ve always loved poetry i m more interested in the environment so i might join the green party unit 1 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 6, 'Period 2 / Reading and comprehension
1 Look at the picture and quotation. Then discuss
 the questions below in pairs or small groups.
‘Life begins at the end
 of your comfort zone.’
1 What do you think the phrase ‘comfort zone’
 might mean?
 2 Why do you think people are often advised
 to move outside their comfort zones?
2 Read the first paragraph of the text and see how close your ideas were to the
 writer’s definition of ‘comfort zone’.
Stepping outside the comfort zone
 Your comfort zone is, as the name suggests, the area where you feel comfortable. We all have one,
 whether we know it or not: it’s the set of routines and known abilities that make us feel safe because
 we’re confident that we can manage and are unlikely to be challenged by anything unexpected or
 worrying. Obviously, staying inside your comfort zone has many benefits, especially at times when
 5 you’re feeling under stress.
On the other hand, we’re often told in ‘self-help’ books that it’s a good idea to do things that are
 outside our comfort zones. In fact, many studies have shown that an important factor in helping people
 feel positive about themselves is the feeling that they are developing and making progress in their
 lives. You won’t reach your full potential if you only do what you know you are able to do. We all want to
 10 improve ourselves, for example by learning something new, becoming more creative or getting fit.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 look at the picture and quotation then discuss the questions below in pairs or small groups life begins at the end of your comfort zone 1 what do you think the phrase comfort zone might mean 2 why do you think people are often advised to move outside their comfort zones 2 read the first paragraph of the text and see how close your ideas were to the writer s definition of comfort zone stepping outside the comfort zone your comfort zone is as the name suggests the area where you feel comfortable we all have one whether we know it or not it s the set of routines and known abilities that make us feel safe because we re confident that we can manage and are unlikely to be challenged by anything unexpected or worrying obviously staying inside your comfort zone has many benefits especially at times when 5 you re feeling under stress on the other hand we re often told in self help books that it s a good idea to do things that are outside our comfort zones in fact many studies have shown that an important factor in helping people feel positive about themselves is the feeling that they are developing and making progress in their lives you won t reach your full potential if you only do what you know you are able to do we all want to 10 improve ourselves for example by learning something new becoming more creative or getting fit');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 6, 'Unfortunately, people often get stuck in their comfort zones and don’t feel able to try different things.
 There are various possible reasons for this. They may be afraid of failing or unsure how to begin. Many
 people think ‘This is the way I am and I’ll never change’, using this as an excuse for not trying something
 new. Whatever the reason may be, it’s sometimes necessary to force yourself to do something you’d
 15 rather not do. Once you’ve made the effort, though, the door to new experiences will be open and
you’ll probably wonder why you thought it was a problem.
6 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'unfortunately people often get stuck in their comfort zones and don t feel able to try different things there are various possible reasons for this they may be afraid of failing or unsure how to begin many people think this is the way i am and i ll never change using this as an excuse for not trying something new whatever the reason may be it s sometimes necessary to force yourself to do something you d 15 rather not do once you ve made the effort though the door to new experiences will be open and you ll probably wonder why you thought it was a problem 6 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 7, 'Period 2 / Reading and comprehension
3 Read the rest of the text. Then complete the tasks below.
 1 Replace the underlined parts of the sentences with words or phrases from the text.
 (The sentences are in the same order as the words in the text.)
 1 I only need one more card to make a complete group.
 2 We often get bored with the same everyday things we do regularly.
 3 I know a lot about the subject, so I’m quite sure that I’ll succeed.
 4 I’m not sure why she feels tired, but I think stress may be a part of the reason.
 5 She isn’t a great singer yet, but she has great possibilities for the future.
 6 He’s very good at making artistic things. Apart from writing poetry and songs,
 he paints wonderful pictures.
 7 With its wheels in the soft ground, the car was completely unable to move.
 8 I’m sure he isn’t really ill. I think it’s just an untrue reason for not working hard.
2 Match the pronouns (highlighted in the text) with the nouns or noun phrases that they refer to.
Pronoun Refers to …
 1 one (line 1) a doing something new
 2 they (line 8) b the idea that you can’t change yourself
 3 this (line 12) c getting stuck
 4 this (line 13) d a comfort zone
 5 it (line 16) e people');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 3 read the rest of the text then complete the tasks below 1 replace the underlined parts of the sentences with words or phrases from the text the sentences are in the same order as the words in the text 1 i only need one more card to make a complete group 2 we often get bored with the same everyday things we do regularly 3 i know a lot about the subject so i m quite sure that i ll succeed 4 i m not sure why she feels tired but i think stress may be a part of the reason 5 she isn t a great singer yet but she has great possibilities for the future 6 he s very good at making artistic things apart from writing poetry and songs he paints wonderful pictures 7 with its wheels in the soft ground the car was completely unable to move 8 i m sure he isn t really ill i think it s just an untrue reason for not working hard 2 match the pronouns highlighted in the text with the nouns or noun phrases that they refer to pronoun refers to 1 one line 1 a doing something new 2 they line 8 b the idea that you can t change yourself 3 this line 12 c getting stuck 4 this line 13 d a comfort zone 5 it line 16 e people');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 7, '3 Complete the sentences with phrases from the text (3 words maximum).
 1 Staying in your comfort zone is a way of avoiding events.
 2 People often prefer to stay in their comfort zones, particularly if they are
 .
 3 often recommend leaving your comfort zone.
 4 Knowing that you are developing helps you feel yourself.
 5 Sometimes people don’t do something different because they don’t know
 .
 6 You may have to to do something new, but you won’t be sorry.
4 Discuss this question in pairs.
 What kind of activities are in your own comfort zone, and what kind are definitely outside it?
I’m quite comfortable talking to I’m the same, especially
 friends, but talking to strangers speaking in public – that’s a long
 is outside my comfort zone. way outside my comfort zone.
Unit 1 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 complete the sentences with phrases from the text 3 words maximum 1 staying in your comfort zone is a way of avoiding events 2 people often prefer to stay in their comfort zones particularly if they are 3 often recommend leaving your comfort zone 4 knowing that you are developing helps you feel yourself 5 sometimes people don t do something different because they don t know 6 you may have to to do something new but you won t be sorry 4 discuss this question in pairs what kind of activities are in your own comfort zone and what kind are definitely outside it i m quite comfortable talking to i m the same especially friends but talking to strangers speaking in public that s a long is outside my comfort zone way outside my comfort zone unit 1 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 8, 'Period 3 / Language and vocabulary study
1 Look at the two groups of examples. Then complete the grammar rules.
Examples
 People often get stuck in their comfort zones.
 Clubs and societies are a vital part of college life.
 It seems as if everyone is speaking a different language.
Complete the grammar rules
 1 We use the present tense to talk about regular
 or repeated actions, especially with ‘frequency adverbs’ like
 .
 2 We also use this tense for general truths that don’t change, and for
 some state verbs that are not actions, for example or like.
Examples
 We all want to feel we are making progress in our lives.
 Mahmoud’s English is getting better quickly.
 Freshers are gathering in the hall right now.
 Please be quiet. I’m thinking.
 Many people think they can’t change their lives.
Complete the grammar rules
 3 We use the present tense to describe actions that are
 in progress at or around the time of speaking, or to talk about
 continuous change that isn’t finished yet.
 4 Some state verbs, for example , can be used in both
 tenses ( and ) but with a
 different meaning, according to whether or not the verb is an action.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the two groups of examples then complete the grammar rules examples people often get stuck in their comfort zones clubs and societies are a vital part of college life it seems as if everyone is speaking a different language complete the grammar rules 1 we use the present tense to talk about regular or repeated actions especially with frequency adverbs like 2 we also use this tense for general truths that don t change and for some state verbs that are not actions for example or like examples we all want to feel we are making progress in our lives mahmoud s english is getting better quickly freshers are gathering in the hall right now please be quiet i m thinking many people think they can t change their lives complete the grammar rules 3 we use the present tense to describe actions that are in progress at or around the time of speaking or to talk about continuous change that isn t finished yet 4 some state verbs for example can be used in both tenses and but with a different meaning according to whether or not the verb is an action');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 8, '⌘ Reminder
 Many verbs (sometimes called ‘stative’ verbs) can’t usually be used in a continuous tense because they
 describe states, not actions. These include:
 like, love, hate, prefer, etc. remember recognise
 want suppose understand
 seem agree think (= have an opinion)
 know mean have (= own)
 believe realise look (= seem, appear)
 Notice that the last three (in red) can be used in continuous tenses when they have a different meaning from
 the one shown in brackets.
 We have three bedrooms in our new house.
 Sorry, you can’t speak to him now. He’s having a shower.
 He’s looking in the mirror and he looks very smart.
 I think this bike is cool. I’m really thinking about buying one.
8 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'reminder many verbs sometimes called stative verbs can t usually be used in a continuous tense because they describe states not actions these include like love hate prefer etc remember recognise want suppose understand seem agree think have an opinion know mean have own believe realise look seem appear notice that the last three in red can be used in continuous tenses when they have a different meaning from the one shown in brackets we have three bedrooms in our new house sorry you can t speak to him now he s having a shower he s looking in the mirror and he looks very smart i think this bike is cool i m really thinking about buying one 8 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 9, 'Period 3 / Language and vocabulary study
2 Complete the sentences with the verbs in the box.
 realise hope recognise seem believe suppose
1 I this is the right answer, but I’m not really sure.
 2 We that this problem will be solved very soon.
 3 Those people to be arguing, but I can’t hear very clearly.
 4 Not many people how good he is at painting.
 5 Have we met before? I your face.
 6 He says he’s ill, but I’m not sure if I him.
3 Circle the correct option to complete the sentences.
 1 I’m sorry, but I’m not agreeing / don’t agree with what you’re saying.
 2 What happens / is happening outside?
 3 I’m not enjoying / don’t enjoy parties normally, but I enjoy / am enjoying this one.
 4 She might be able to see you, but she talks / is talking to a customer and it sometimes
 takes / is taking a long time.
 5 He works / is working in the afternoons, but today he takes / is taking his son to the doctor.
 6 That man looks / is looking rather strange.
 7 Everyone looks / is looking out of the window.
 8 What do you think / are you thinking the reason for her success is?
 9 You’re very quiet. What do you think / are you thinking about?
 10 He has / is having a shower because he has / is having an important appointment.
Period 4 / Language and vocabulary study');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 2 complete the sentences with the verbs in the box realise hope recognise seem believe suppose 1 i this is the right answer but i m not really sure 2 we that this problem will be solved very soon 3 those people to be arguing but i can t hear very clearly 4 not many people how good he is at painting 5 have we met before i your face 6 he says he s ill but i m not sure if i him 3 circle the correct option to complete the sentences 1 i m sorry but i m not agreeing don t agree with what you re saying 2 what happens is happening outside 3 i m not enjoying don t enjoy parties normally but i enjoy am enjoying this one 4 she might be able to see you but she talks is talking to a customer and it sometimes takes is taking a long time 5 he works is working in the afternoons but today he takes is taking his son to the doctor 6 that man looks is looking rather strange 7 everyone looks is looking out of the window 8 what do you think are you thinking the reason for her success is 9 you re very quiet what do you think are you thinking about 10 he has is having a shower because he has is having an important appointment period 4 language and vocabulary study');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 9, '1 Look at the two examples. Then answer the questions below.
 1 Are the meanings of the two sentences different or more or
 Examples less the same?
 I’ve also joined two other clubs.
 2 Does the first sentence (in the present perfect tense) tell us
 I’m also a member of two other clubs.
 more about the past or the present?
2 Complete the present meanings of what these people are saying.
1 No thanks. I’ve already eaten. Thank you for the offer, but I’m not .
2 They’ve arrived at last. We can start. They’re now, so we don’t need to
 any more.
3 We’ve already met. We each other.
4 Have you heard of that man? Do who he is?
5 I haven’t studied this before. I about this subject.
Unit 1 9');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 look at the two examples then answer the questions below 1 are the meanings of the two sentences different or more or examples less the same i ve also joined two other clubs 2 does the first sentence in the present perfect tense tell us i m also a member of two other clubs more about the past or the present 2 complete the present meanings of what these people are saying 1 no thanks i ve already eaten thank you for the offer but i m not 2 they ve arrived at last we can start they re now so we don t need to any more 3 we ve already met we each other 4 have you heard of that man do who he is 5 i haven t studied this before i about this subject unit 1 9');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 10, 'Period 4 / Language and vocabulary study
3 Look at the examples. Then answer the questions below.
Examples
 I’ve joined the Palestine Society. (present perfect simple)
 I’ve participated in three events so far.
 I’ve been studying English for five years. (present perfect continuous)
 She’s under stress because she’s been studying so much.
Which tense talks about:
 1 recent past experience important at the time of speaking?
 2 general past experience (‘indefinite time’: the experience itself is what matters)?
 3 actions that began in the past and have continued up to present?
 4 unfinished actions that have been in progress throughout the period?
4 Complete the sentences with the correct tense of the verbs in brackets: present perfect
 simple or continuous.
 1 You should go to bed. You’ve on the computer for over two hours. (play)
 2 How many times has he to his family this month? (write)
 3 He’s with friends for too long. He needs to find a house of his own. (stay)
 4 I can’t find my pen. Where have you it? (put)
 5 I think someone has my phone. The battery is nearly dead. (use)
 6 What has he all this time? We’ve for more than
 an hour. (do / wait)
 7 I have him for nearly ten years. (know)
 8 They have away for three nights. (be)
 9 You were away a long time. What have you ? (do)
 10 I’ve talked to him on the phone, but we have never . (meet)
5 Write the full questions. Then ask and answer them with a partner.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 3 look at the examples then answer the questions below examples i ve joined the palestine society present perfect simple i ve participated in three events so far i ve been studying english for five years present perfect continuous she s under stress because she s been studying so much which tense talks about 1 recent past experience important at the time of speaking 2 general past experience indefinite time the experience itself is what matters 3 actions that began in the past and have continued up to present 4 unfinished actions that have been in progress throughout the period 4 complete the sentences with the correct tense of the verbs in brackets present perfect simple or continuous 1 you should go to bed you ve on the computer for over two hours play 2 how many times has he to his family this month write 3 he s with friends for too long he needs to find a house of his own stay 4 i can t find my pen where have you it put 5 i think someone has my phone the battery is nearly dead use 6 what has he all this time we ve for more than an hour do wait 7 i have him for nearly ten years know 8 they have away for three nights be 9 you were away a long time what have you do 10 i ve talked to him on the phone but we have never meet 5 write the full questions then ask and answer them with a partner');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 10, 'How many English I’ve read a few at school, but
 books have you read? I’ve only read one at home.
1 What kind of music / you / prefer?
 2 How often / you / go to the cinema?
 3 you / enjoy / playing computer games?
 4 you / enjoy / this lesson?
 5 you / ever / speak in public?
 6 How many text or SMS messages / you / send today?
 7 How long you / study English?
 8 What / you / do / on Sundays?
10 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'how many english i ve read a few at school but books have you read i ve only read one at home 1 what kind of music you prefer 2 how often you go to the cinema 3 you enjoy playing computer games 4 you enjoy this lesson 5 you ever speak in public 6 how many text or sms messages you send today 7 how long you study english 8 what you do on sundays 10 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 11, 'Period 5 / Integrated skills
1 Look at the advert. Then answer the questions below.
Foundation courses with ICSR
 Not quite ready for university?
 Some students feel that starting a university course is
 something they don’t want to do immediately after they’ve
 left school. Perhaps they think they’d have a better chance of
 being accepted after further study, or that they’d get more out
 of university study once they’ve extended what they know. Or
 maybe they want to study abroad, but aren’t confident about
 their language ability.
 If this sounds like you, one of our Foundation Courses could well
 be the answer. To find out more, visit our website www.icsr.org.
1 What is a foundation course?
 2 What kind of students are foundation courses good for?
2 Listen to a student talking about her future. Then answer the questions.
 1 What is the student’s main interest?
 2 What is she planning to do after June this year?
 3 What does she want to do next year?
3 Listen again and complete the notes.
Name of course: (1)
 Length of course: (2)
 Wants this to be her future (3)
 Interested in environment since she was (4)
Main school subjects: (5) , geography, (6)
 Member of (7) since starting secondary
 school (president for last (8) )
Future plan:
 1 Final exams in (9)
 2 Finish college course
 3 Apply for (10) course
 at university
 4 Work in field of climate change (especially effect on (11)
 )
Unit 1 11');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 look at the advert then answer the questions below foundation courses with icsr not quite ready for university some students feel that starting a university course is something they don t want to do immediately after they ve left school perhaps they think they d have a better chance of being accepted after further study or that they d get more out of university study once they ve extended what they know or maybe they want to study abroad but aren t confident about their language ability if this sounds like you one of our foundation courses could well be the answer to find out more visit our website www icsr org 1 what is a foundation course 2 what kind of students are foundation courses good for 2 listen to a student talking about her future then answer the questions 1 what is the student s main interest 2 what is she planning to do after june this year 3 what does she want to do next year 3 listen again and complete the notes name of course 1 length of course 2 wants this to be her future 3 interested in environment since she was 4 main school subjects 5 geography 6 member of 7 since starting secondary school president for last 8 future plan 1 final exams in 9 2 finish college course 3 apply for 10 course at university 4 work in field of climate change especially effect on 11 unit 1 11');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 12, 'Period 5 / Integrated skills
4 Complete the application form. Use your notes from Activities 2 and 3, and what you
 learnt in Periods 3 and 4.
International College for Scientific Research
Application form
Name: Maria Pendleton Age: 18
 Title of course you are applying for: Environment Studies
Please explain in about 200 words your reasons for choosing this course, your experience in the
 field and how you expect your interest in the subject to develop.
I am applying for this course because I (1) interested in the
 subject of the environment for many years, and I would like to work in this field as a career
 in the future.
 I (2) books about environmental science since I
 was
 (3) old, so I know quite a lot about the basic ideas, but I need
 to extend what I already know.
At the moment, I am studying (4) , (5) and English as my main
 subjects at school, and I believe these subjects will all be useful in the (6) I
 (7) chosen. (8) I started secondary school, I have been a
 member
 of the school (9) , and have been President of the society for
 (10) .
After finishing my final exams in (11) , I plan to spend a year doing this
 course, and I will then apply to university to study (12) . My
 general aim is to study (13) and especially its impact on (14)
 life. I believe this is one of the most important problems that we face in the
 21st century.
I hope my application is successful, and I am looking forward to studying at your college.
12 Unit 1');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 4 complete the application form use your notes from activities 2 and 3 and what you learnt in periods 3 and 4 international college for scientific research application form name maria pendleton age 18 title of course you are applying for environment studies please explain in about 200 words your reasons for choosing this course your experience in the field and how you expect your interest in the subject to develop i am applying for this course because i 1 interested in the subject of the environment for many years and i would like to work in this field as a career in the future i 2 books about environmental science since i was 3 old so i know quite a lot about the basic ideas but i need to extend what i already know at the moment i am studying 4 5 and english as my main subjects at school and i believe these subjects will all be useful in the 6 i 7 chosen 8 i started secondary school i have been a member of the school 9 and have been president of the society for 10 after finishing my final exams in 11 i plan to spend a year doing this course and i will then apply to university to study 12 my general aim is to study 13 and especially its impact on 14 life i believe this is one of the most important problems that we face in the 21st century i hope my application is successful and i am looking forward to studying at your college 12 unit 1');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 13, 'Period 6 / Writing
1 Look again at the application in Period 5. Then discuss the questions below in pairs.
 1 If you applied to do a similar foundation course, what subject would you choose, and why?
 2 How do your previous experience and your present studies show your interest in this field?
 3 Are there any phrases or full sentences in the application from Period 5 that you could use
 in your own application? Underline them.
2 Now write your own application using the information you discussed in Activity 1.
 When you have finished, show it to your partner.
Inter n ation a l College
 of A r t s, Science a n d Technolo gy
Application form
Name: Age:
 Title of course you are applying for:
Please explain in about 200 words your reasons for choosing this course, your experience in the
 field and how you expect your interest in the subject to develop.
In this Unit you have learnt about:
 ▶▶ doing new and different things
▶▶ present simple and continuous tenses (revision)
▶▶ present meanings of the present perfect tense
▶▶ present perfect simple and continuous tenses
▶▶ writing college application forms
Unit 1 13');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 1 look again at the application in period 5 then discuss the questions below in pairs 1 if you applied to do a similar foundation course what subject would you choose and why 2 how do your previous experience and your present studies show your interest in this field 3 are there any phrases or full sentences in the application from period 5 that you could use in your own application underline them 2 now write your own application using the information you discussed in activity 1 when you have finished show it to your partner inter n ation a l college of a r t s science a n d technolo gy application form name age title of course you are applying for please explain in about 200 words your reasons for choosing this course your experience in the field and how you expect your interest in the subject to develop in this unit you have learnt about doing new and different things present simple and continuous tenses revision present meanings of the present perfect tense present perfect simple and continuous tenses writing college application forms unit 1 13');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 14, '2
 UNIT
Under pressure
 1 Read the introduction to a magazine article. What time management tips do you think the
 article might contain?
Do you sometimes feel that you’re wasting a lot of your time and not getting enough done?
 Don’t worry – you’re not alone. Most of us fail to manage our time effectively. There are lots
 of books about time management on the market, but you don’t need to waste time (and
 money) reading them. Here are some tried and tested tips for getting things done.
2 Read the main article quickly. Then choose the best title A–E for each tip.
 A Look after yourself B First things first
 C Just do it! D One step at a time
 E Keep going');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 unit under pressure 1 read the introduction to a magazine article what time management tips do you think the article might contain do you sometimes feel that you re wasting a lot of your time and not getting enough done don t worry you re not alone most of us fail to manage our time effectively there are lots of books about time management on the market but you don t need to waste time and money reading them here are some tried and tested tips for getting things done 2 read the main article quickly then choose the best title a e for each tip a look after yourself b first things first c just do it d one step at a time e keep going');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 14, 'Tip 1: TIME MANAGEMENT
 It’s so easy to make excuses and find ways to avoid
 the thing you know you should be doing. Experts
 advise us to break this habit by becoming aware of Tip 2:
 our own excuses. The ‘right time’ to do something
 never arrives: the best time to do something is It’s important to make yourself a
 usually now. Once you’ve got started, you’ll ‘to do’ list or exam revision timetable,
 probably find that it wasn’t as hard as you thought. but remember that listing things isn’t
 the same as doing them (see Tip 1!).
 Once you’ve worked out what needs
 to be done, decide which tasks have
 Tip 5: the highest priority and which can
 You can’t always make your brain be left till later.
 work ‘on demand’. Don’t spend too
 long on one task, and learn to
 recognise when you’re slowing down.
 Divide large tasks into smaller parts
 that are easier to manage, and reward Tip 3:
 yourself for completing them by
 doing something fun. It’s inevitable that things don’t always
 go as well as you expect them to. If
 you find that you’ve ‘hit a wall’, there
 are two things you can do. First,
 Tip 4: persevere: with a bit more effort, you
 Even if you’re under stress, there’s no point may find that you break through the
 making yourself ill – that will just make the wall. But if that doesn’t work, try
 pressure worse. Make sure you remember to having a (short) break. Do something
 eat regularly and healthily, and, even though it completely different, and come back
 may be hard, try to get enough sleep. to the task.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'tip 1 time management it s so easy to make excuses and find ways to avoid the thing you know you should be doing experts advise us to break this habit by becoming aware of tip 2 our own excuses the right time to do something never arrives the best time to do something is it s important to make yourself a usually now once you ve got started you ll to do list or exam revision timetable probably find that it wasn t as hard as you thought but remember that listing things isn t the same as doing them see tip 1 once you ve worked out what needs to be done decide which tasks have tip 5 the highest priority and which can you can t always make your brain be left till later work on demand don t spend too long on one task and learn to recognise when you re slowing down divide large tasks into smaller parts that are easier to manage and reward tip 3 yourself for completing them by doing something fun it s inevitable that things don t always go as well as you expect them to if you find that you ve hit a wall there are two things you can do first tip 4 persevere with a bit more effort you even if you re under stress there s no point may find that you break through the making yourself ill that will just make the wall but if that doesn t work try pressure worse make sure you remember to having a short break do something eat regularly and healthily and even though it completely different and come back may be hard try to get enough sleep to the task');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 15, 'Period 1 / Reading and comprehension
3 Replace the underlined parts of the sentences below with words or phrases from the text.
 (The part of the text where you can find the words / phrases is given in brackets.)
1 (Introduction) With all the new products available to buy nowadays, it’s very hard to decide which to buy.
2 (Tip 1) She’s starting to notice the impact of things that she says and does on other people.
3 (Tip 2) Studying before an exam can be very stressful, but it’s necessary. When asked to say what they
want in the future, most people say health and happiness are the most important.
4 (Tip 3) If you’re finding a job difficult, it’s important that you don’t give up.
5 (Tip 4) There’s no purpose in trying to open the door. It’s locked.
6 (Tip 5) Young babies expect to be given food whenever they want it. Some parents give their children
something good if they do well in exams.
4 Look at what five students say about exam revision. Then decide which tip from the text is
 the best for each student.
There’s so much to do that it gets confusing
 1 Tip
 and I don’t know where to start.
I sometimes reach a point where I get
 2 Tip
 bored and information just stops.
I get worried and my
 3 Tip
 head starts hurting.
I always seem to find other things
 4 Tip
 to do and time just runs out.
I sometimes think it’s all too
 5 Tip
 hard and want to give up.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 3 replace the underlined parts of the sentences below with words or phrases from the text the part of the text where you can find the words phrases is given in brackets 1 introduction with all the new products available to buy nowadays it s very hard to decide which to buy 2 tip 1 she s starting to notice the impact of things that she says and does on other people 3 tip 2 studying before an exam can be very stressful but it s necessary when asked to say what they want in the future most people say health and happiness are the most important 4 tip 3 if you re finding a job difficult it s important that you don t give up 5 tip 4 there s no purpose in trying to open the door it s locked 6 tip 5 young babies expect to be given food whenever they want it some parents give their children something good if they do well in exams 4 look at what five students say about exam revision then decide which tip from the text is the best for each student there s so much to do that it gets confusing 1 tip and i don t know where to start i sometimes reach a point where i get 2 tip bored and information just stops i get worried and my 3 tip head starts hurting i always seem to find other things 4 tip to do and time just runs out i sometimes think it s all too 5 tip hard and want to give up');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 15, '5 Discuss the questions below in pairs or small groups.
 1 Do you ever have problems managing your time? Why? / Why not?
 2 Which (if any) of the tips in the article would you find useful?
Unit 2 15');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 discuss the questions below in pairs or small groups 1 do you ever have problems managing your time why why not 2 which if any of the tips in the article would you find useful unit 2 15');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 16, 'Period 2 / Reading and comprehension
1 Discuss the question below in pairs or small groups.
 When young people in Australia were asked what they worried most about, the seven answers below were
 the most important. Which do you think were higher, and which lower?
 Fitting in with peers* Getting into debt** Finding a job Passing exams
 Relationships The environment Health
 * = being accepted by others in your social group ** = borrowing money that you have to pay back
2 Read the news story below quickly to find out the results. Then enter them on the chart.
 What young Australians worry most about
7
6
4=
4=
3
2
1
3 Read the story more carefully. Then complete the tasks on page 17.
THE DAILY NEWS Wednesday 27 Feb 20—');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 discuss the question below in pairs or small groups when young people in australia were asked what they worried most about the seven answers below were the most important which do you think were higher and which lower fitting in with peers getting into debt finding a job passing exams relationships the environment health being accepted by others in your social group borrowing money that you have to pay back 2 read the news story below quickly to find out the results then enter them on the chart what young australians worry most about 7 6 4 4 3 2 1 3 read the story more carefully then complete the tasks on page 17 the daily news wednesday 27 feb 20');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 16, 'The results of a new poll show that financial Other concerns mentioned by large numbers of
 problems have taken over from the environment young people also tended to be personal rather
 as the main concerns for young people. The
 than social, including worries about relationships
 survey asked over 12,000 people aged between 25
 (2nd), health (3rd) and ‘fitting in with peers’
 5 14 and 18 what they were most worried about.
 (4th=).
 The clear ‘winner’ was ‘finding a job’, while the
 environment was only the seventh greatest worry. Annette Coleman, director of the Green
 This compares with similar polls in the last fifteen Earth organisation, said yesterday that she was
 years, when environmental worries came first. ‘disapp ointed, but not surprised’ at the fall in the
 30 numbe
 10 One of the poll’s organisers commented that the r of young people concerned about the
 results demonstrated a clear change in attitude. environment. ‘It’s not that environmental concerns
 ‘It’s not just that getting a job is the main worry,’ are less urgent than before – quite the opposite
 he said. ‘Also included in the top six worries were in fact. It’s just that after decades of publicity on
 getting into debt (6th) and passing exams (4th=). topics like climate change, so little has actually
 15 I’m
 convinced that there’s a connection. Because 35 changed. A lot of people get the feeling that there’s
 of changes in the job market, there is more and nothing we can do about it, and young people in
 more pressure on young people nowadays to particular tend to be impatient. Of course, the
 pass exams and go on to university in the hope of other thing is that in times of economic difficulty,
 finding a good job. Rising university fees make people are more likely to focus on worries that
 20 it inevita
 ble that many students graduate from 40 are more immediate and have an impact
 on their
 university with huge debts.’ daily lives.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'the results of a new poll show that financial other concerns mentioned by large numbers of problems have taken over from the environment young people also tended to be personal rather as the main concerns for young people the than social including worries about relationships survey asked over 12 000 people aged between 25 2nd health 3rd and fitting in with peers 5 14 and 18 what they were most worried about 4th the clear winner was finding a job while the environment was only the seventh greatest worry annette coleman director of the green this compares with similar polls in the last fifteen earth organisation said yesterday that she was years when environmental worries came first disapp ointed but not surprised at the fall in the 30 numbe 10 one of the poll s organisers commented that the r of young people concerned about the results demonstrated a clear change in attitude environment it s not that environmental concerns it s not just that getting a job is the main worry are less urgent than before quite the opposite he said also included in the top six worries were in fact it s just that after decades of publicity on getting into debt 6th and passing exams 4th topics like climate change so little has actually 15 i m convinced that there s a connection because 35 changed a lot of people get the feeling that there s of changes in the job market there is more and nothing we can do about it and young people in more pressure on young people nowadays to particular tend to be impatient of course the pass exams and go on to university in the hope of other thing is that in times of economic difficulty finding a good job rising university fees make people are more likely to focus on worries that 20 it inevita ble that many students graduate from 40 are more immediate and have an impact on their university with huge debts daily lives');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 17, 'Period 2 / Reading and comprehension
1 Match the words from the text with their meanings. (The words are in the same order as in the text.)
WORDS FROM THE TEXT MEANINGS
 1 convinced a around the present time
 2 nowadays b connected with yourself
 3 fees c not wanting to wait
 4 inevitable d sad because of an unexpected result
 5 personal e money you pay for a service
 6 disappointed f impossible to avoid
 7 impatient g sure or certain that something is true
2 Use the words in Part 1 to complete the sentences below.
 1 Don’t be so , I’ll be finished soon.
 2 We all make mistakes sometimes, so it’s that you will too.
 3 There are some problems with this idea. I’m not really it will work.
 4 He was because he thought he would get better results than he did.
 5 She didn’t go to a private school because her parents couldn’t afford the .
 6 The form asks for a lot of details like age and nationality.
 7 Students have more money worries than they had in the past.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 match the words from the text with their meanings the words are in the same order as in the text words from the text meanings 1 convinced a around the present time 2 nowadays b connected with yourself 3 fees c not wanting to wait 4 inevitable d sad because of an unexpected result 5 personal e money you pay for a service 6 disappointed f impossible to avoid 7 impatient g sure or certain that something is true 2 use the words in part 1 to complete the sentences below 1 don t be so i ll be finished soon 2 we all make mistakes sometimes so it s that you will too 3 there are some problems with this idea i m not really it will work 4 he was because he thought he would get better results than he did 5 she didn t go to a private school because her parents couldn t afford the 6 the form asks for a lot of details like age and nationality 7 students have more money worries than they had in the past');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 17, '3 Choose the best summary of what Annette Coleman says.
 A I’m disappointed that so many people are more worried about themselves than the future of the
 planet. Young people today are too impatient. Problems like climate change take a long time to
 solve, so it’s not surprising that nothing seems to happen.
 B Many people feel that there is no point worrying about the environment because we can’t change
 anything. It’s understandable that young people in a difficult financial situation are more worried
 about their personal problems.
 C Environmental problems like climate change are even more important nowadays. We need more
 publicity to persuade young people to do as much as they can to help solve these problems.
4 Discuss the questions in pairs or small groups.
 1 How do you think the results might be different if young Palestinians answered a poll like this?
 2 Do you and your friends have any concerns that are not included in the results in Activity 2?
I think young Palestinians
 are more worried about …
 than …
One concern for young
 Palestinians is the
 problem of …
Unit 2 17');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 choose the best summary of what annette coleman says a i m disappointed that so many people are more worried about themselves than the future of the planet young people today are too impatient problems like climate change take a long time to solve so it s not surprising that nothing seems to happen b many people feel that there is no point worrying about the environment because we can t change anything it s understandable that young people in a difficult financial situation are more worried about their personal problems c environmental problems like climate change are even more important nowadays we need more publicity to persuade young people to do as much as they can to help solve these problems 4 discuss the questions in pairs or small groups 1 how do you think the results might be different if young palestinians answered a poll like this 2 do you and your friends have any concerns that are not included in the results in activity 2 i think young palestinians are more worried about than one concern for young palestinians is the problem of unit 2 17');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 18, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then complete the grammar rules.
Examples
 Some of us fail to manage our time effectively.
 Experts advise us to break this habit.
 They told us not to spend too long on one task.
Complete the grammar rules
 1 We use the infinitive form (with to) after certain verbs like
 , want, ask and tell.
 2 When an object is needed, it goes the verb and
 the infinitive.
 3 When the sentence is negative, we put the word not
 the infinitive.
2 Complete the sentences with the verbs in the box + (not) to. decide agree
 1 She won’t like it if you do what she asked. promise refuse
 2 I’m sure they’ll stay when they see how enjoyable the place is. offer manage
3 I didn’t catch the early bus, so I was late.
 4 If you lend your phone to me, I lose it.
 5 When there’s a problem, they always help.
 6 Let’s shake hands and forget the argument.
3 Look at the examples. Then complete the grammar rules.
Examples
 Not many students enjoy revising for exams.
 Although there was little chance of rain, he insisted on taking his umbrella.
Complete the grammar rules
 1 We use the -ing form after certain verbs like and like.
 2 We always use the -ing form after like in, on, about, etc.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then complete the grammar rules examples some of us fail to manage our time effectively experts advise us to break this habit they told us not to spend too long on one task complete the grammar rules 1 we use the infinitive form with to after certain verbs like want ask and tell 2 when an object is needed it goes the verb and the infinitive 3 when the sentence is negative we put the word not the infinitive 2 complete the sentences with the verbs in the box not to decide agree 1 she won t like it if you do what she asked promise refuse 2 i m sure they ll stay when they see how enjoyable the place is offer manage 3 i didn t catch the early bus so i was late 4 if you lend your phone to me i lose it 5 when there s a problem they always help 6 let s shake hands and forget the argument 3 look at the examples then complete the grammar rules examples not many students enjoy revising for exams although there was little chance of rain he insisted on taking his umbrella complete the grammar rules 1 we use the ing form after certain verbs like and like 2 we always use the ing form after like in on about etc');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 18, '4 Complete the sentences with the verbs in the box. give up avoid
 1 I didn’t cooking anything, so I went out to a café. feel like mind
 keep finish
 2 The important thing is that you should never trying.
 3 I don’t playing computer games, but it isn’t my favourite way of passing the time.
 4 The cat crossed the road suddenly and the driver couldn’t hitting it.
 5 I’ll call you back as soon as I writing this report.
 6 He doesn’t like it when people interrupting him.
18 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 complete the sentences with the verbs in the box give up avoid 1 i didn t cooking anything so i went out to a café feel like mind keep finish 2 the important thing is that you should never trying 3 i don t playing computer games but it isn t my favourite way of passing the time 4 the cat crossed the road suddenly and the driver couldn t hitting it 5 i ll call you back as soon as i writing this report 6 he doesn t like it when people interrupting him 18 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 19, 'Period 3 / Language and vocabulary study
5 Look at the examples. Then use the nouns in the box to make other on + noun phrases in
 the sentences below.
Examples
 There are lots of books about time management on the market.
 You can’t always make your brain work on demand.
order the way purpose business request
 arrival duty time
1 On at the hotel, please go to the reception desk.
 2 Police officers only have to wear uniforms when they’re on .
 3 The book you need is on and will probably be here next week.
 4 This isn’t a holiday. We’re here on .
 5 He hates people being late, so make sure you’re on .
 6 He stopped to buy a newspaper on home.
 7 I don’t believe it was an accident. I think he did it on .
 8 We will be pleased to send you more details on .
Period 4 / Language and vocabulary study
1 Look at the three groups of examples. Then answer the questions below.
Examples
 A It was getting late and I started / began to feel / feeling worried.
 If you continue to interrupt / interrupting, I’ll ask you to leave.
 B I quite like playing the piano for fun, but I hate practising for long hours.
 I love sitting in the garden and listening to the birds.
 C Hello. I’d like to speak to the manager, please.
 I’d love to come with you to the concert, but I’m really busy.
 I’d hate to live at the top of a really tall building.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 5 look at the examples then use the nouns in the box to make other on noun phrases in the sentences below examples there are lots of books about time management on the market you can t always make your brain work on demand order the way purpose business request arrival duty time 1 on at the hotel please go to the reception desk 2 police officers only have to wear uniforms when they re on 3 the book you need is on and will probably be here next week 4 this isn t a holiday we re here on 5 he hates people being late so make sure you re on 6 he stopped to buy a newspaper on home 7 i don t believe it was an accident i think he did it on 8 we will be pleased to send you more details on period 4 language and vocabulary study 1 look at the three groups of examples then answer the questions below examples a it was getting late and i started began to feel feeling worried if you continue to interrupt interrupting i ll ask you to leave b i quite like playing the piano for fun but i hate practising for long hours i love sitting in the garden and listening to the birds c hello i d like to speak to the manager please i d love to come with you to the concert but i m really busy i d hate to live at the top of a really tall building');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 19, '1 Can we use the infinitive or the -ing form after start / begin and continue, without a big difference in
 meaning?
 2 a Which group of examples have a similar meaning to (not) enjoy?
 b Which verb form do we use after like / love / hate?
3 a Which group of examples have a similar meaning to (not) want?
 b Which verb form do we use after would like / love / hate?
Unit 2 19');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 can we use the infinitive or the ing form after start begin and continue without a big difference in meaning 2 a which group of examples have a similar meaning to not enjoy b which verb form do we use after like love hate 3 a which group of examples have a similar meaning to not want b which verb form do we use after would like love hate unit 2 19');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 20, 'Period 4 / Language and vocabulary study
2 Complete the sentences with like / love / hate + -ing or infinitive form of the verbs
 in brackets.
 1 I’m happy here in the countryside. I would (live) in a city.
 2 She (listen) to music. It’s her favourite way of passing the time.
 3 Would you (go) out to the theatre this evening?
 4 Most young people (get up) early when they’re tired.
 5 He would (be) a famous film star. It’s his dream.
 6 If I had the chance, I would (study) in another country.
3 Some verbs change their meaning when they are followed by the infinitive or -ing forms.
 Look at the examples. Then answer the question below.
Examples
 He was getting tired, so he stopped working.
 We were lost, so we stopped to ask the way.
 Remember to eat regularly and healthily.
 I remember feeling stressed when I was doing school exams.
Which verb and verb form do we use to talk about the following?
 1 stopping one action in order to do another
 2 simply stopping the action you are doing
 3 actions that happened in the past
 4 actions we have to do or should do');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 2 complete the sentences with like love hate ing or infinitive form of the verbs in brackets 1 i m happy here in the countryside i would live in a city 2 she listen to music it s her favourite way of passing the time 3 would you go out to the theatre this evening 4 most young people get up early when they re tired 5 he would be a famous film star it s his dream 6 if i had the chance i would study in another country 3 some verbs change their meaning when they are followed by the infinitive or ing forms look at the examples then answer the question below examples he was getting tired so he stopped working we were lost so we stopped to ask the way remember to eat regularly and healthily i remember feeling stressed when i was doing school exams which verb and verb form do we use to talk about the following 1 stopping one action in order to do another 2 simply stopping the action you are doing 3 actions that happened in the past 4 actions we have to do or should do');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 20, '4 Complete the sentences with the infinitive or -ing form of the verbs in brackets.
 1 The first thing I remember is the sound of my mother singing. (hear)
 2 You shouldn’t stop just because it’s a bit difficult. (try)
 3 I must remember this letter while I’m in town. (post)
 4 If you’re getting confused, remember about what you want to say. (think)
 5 I remember surprised when I first heard the news. (feel)
 6 While walking along the street, I saw him stop in a shop window. (look)
5 Work in pairs. Write sentences in answer to the questions below.
 1 A friend is getting stressed about exam revision. What would you advise him/her to do?
 2 What hobby do you like doing, and which new hobby would you like to do in the future?
 3 What do you have to remember to do in the next few days?
 4 Is there anything in your life that you would like to stop doing?
 5 What should you remember to do before going on a long journey?
 6 What should you stop doing if you want to be fit?
20 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 complete the sentences with the infinitive or ing form of the verbs in brackets 1 the first thing i remember is the sound of my mother singing hear 2 you shouldn t stop just because it s a bit difficult try 3 i must remember this letter while i m in town post 4 if you re getting confused remember about what you want to say think 5 i remember surprised when i first heard the news feel 6 while walking along the street i saw him stop in a shop window look 5 work in pairs write sentences in answer to the questions below 1 a friend is getting stressed about exam revision what would you advise him her to do 2 what hobby do you like doing and which new hobby would you like to do in the future 3 what do you have to remember to do in the next few days 4 is there anything in your life that you would like to stop doing 5 what should you remember to do before going on a long journey 6 what should you stop doing if you want to be fit 20 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 21, 'Period 5 / Integrated skills
1 Discuss the question in pairs or small groups.
 Many universities and colleges ask for a ‘personal statement’ together with every application for a course.
 What do you think these should (and shouldn’t) include?
I guess they’ll probably want I don’t think they’ll want
 you to write about things to hear your personal
 that you’ve done in your life. opinions on things.
2 Look at the advice in the table. Then put the words and phrases in the box in the correct
 place in the ‘DO’ column.
 plan your statement in particular check outside education
 stand out word limit future aims');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 discuss the question in pairs or small groups many universities and colleges ask for a personal statement together with every application for a course what do you think these should and shouldn t include i guess they ll probably want i don t think they ll want you to write about things to hear your personal that you ve done in your life opinions on things 2 look at the advice in the table then put the words and phrases in the box in the correct place in the do column plan your statement in particular check outside education stand out word limit future aims');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 21, 'DO … DON’T …
 say why you are applying (and why for this course make (1) statements (e.g. ‘I have
 (1) ) always been interested in Economics.’)
 explain what makes you suitable (e.g. the skills make (2) claims (e.g. ‘I am a very
 you have) determined person.’)
 give examples of things you’ve done mention (3) points or make
 (2) (but only if they (4) for things you haven’t done
 show something about you)
 say what your (3) are use famous (5) (they want to
 (if you’re not sure, just say what you hope to gain know what you think, not someone else)
 from the course)
 make yourself (4) from try to be (6) (it usually doesn’t
 other applicants work)
 (5) your spelling and use (7) , bold type, etc. for
 grammar (and get someone else to look at it too) emphasis
 (6) and do plenty of (8) from online examples
 research (universities have ways of checking this)
 make sure you keep under the leave it till the (9)
 (7)
3 Listen to a man giving advice about writing
 personal statements. Complete the ‘DON’T’
 column in the table in Activity 2.
Unit 2 21');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'do don t say why you are applying and why for this course make 1 statements e g i have 1 always been interested in economics explain what makes you suitable e g the skills make 2 claims e g i am a very you have determined person give examples of things you ve done mention 3 points or make 2 but only if they 4 for things you haven t done show something about you say what your 3 are use famous 5 they want to if you re not sure just say what you hope to gain know what you think not someone else from the course make yourself 4 from try to be 6 it usually doesn t other applicants work 5 your spelling and use 7 bold type etc for grammar and get someone else to look at it too emphasis 6 and do plenty of 8 from online examples research universities have ways of checking this make sure you keep under the leave it till the 9 7 3 listen to a man giving advice about writing personal statements complete the don t column in the table in activity 2 unit 2 21');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 22, 'Period 5 / Integrated skills
4 Read the first paragraphs of a student’s
 personal statement. Then discuss the PERSONAL STATEMENT
 questions below in pairs or small groups. I am applying for a course in theatre studies
 because I’m sure this is where my future is. For
 1 What is wrong with the statement?
 me, the theatre is like a window that looks into
 How many examples can you find? life. This is why I’ve been interested in it since
 2 Is there anything right about it? I was a young girl. As Shakespeare wrote: ‘All
 the world’s a stage’. I must say, though, that
 my first experience of being on stage was a
 I don’t think she disaster. I was in a school play when I was
 should mention this. about seven years old and I forgot my lines and
 started crying! But I’ve been in lots of plays
 since then, and I’m sure I’ve got a lot better. It
 This part is not too couldn’t be much worse, could it?
 bad because …
 As you can see from my application form, I got
 good grades in my Year 11 exams, especially
 in English and geography. I recently returned
 from a geography trip to Greece, and I learnt a
 lot from it. It was quite hard, but I am the kind
 of person who doesn’t give up.
Period 6 / Writing
1 Read the suggested plan for a personal statement. Then add the paragraph headings A–C
 in the correct places.
 A What have you done?    B Why are you applying?    C Why are you suitable for the course?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 4 read the first paragraphs of a student s personal statement then discuss the personal statement questions below in pairs or small groups i am applying for a course in theatre studies because i m sure this is where my future is for 1 what is wrong with the statement me the theatre is like a window that looks into how many examples can you find life this is why i ve been interested in it since 2 is there anything right about it i was a young girl as shakespeare wrote all the world s a stage i must say though that my first experience of being on stage was a i don t think she disaster i was in a school play when i was should mention this about seven years old and i forgot my lines and started crying but i ve been in lots of plays since then and i m sure i ve got a lot better it this part is not too couldn t be much worse could it bad because as you can see from my application form i got good grades in my year 11 exams especially in english and geography i recently returned from a geography trip to greece and i learnt a lot from it it was quite hard but i am the kind of person who doesn t give up period 6 writing 1 read the suggested plan for a personal statement then add the paragraph headings a c in the correct places a what have you done b why are you applying c why are you suitable for the course');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 22, 'PERSONAL STATEMENT PLAN
 Paragraph 1:
 Give your reasons for choosing the course.
 Say why the subject interests you.
 Explain how your interest developed.
 Mention your ambitions for the future.
 Paragraph 2:
 Mention subjects you are studying (connected with the course).
 Describe any extra reading you’ve done around the subject.
 Give examples of activities (in and outside school) that show your interest.
 (These could include visits, talks, work experience, volunteering.)
 Paragraph 3:
 Give evidence that you are the right person.
 Mention skills that you have that will help you during the course.
 (These can include non-academic skills like teamwork or time management.)
 Say how your studies and extra activities developed these skills.
22 Unit 2');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'personal statement plan paragraph 1 give your reasons for choosing the course say why the subject interests you explain how your interest developed mention your ambitions for the future paragraph 2 mention subjects you are studying connected with the course describe any extra reading you ve done around the subject give examples of activities in and outside school that show your interest these could include visits talks work experience volunteering paragraph 3 give evidence that you are the right person mention skills that you have that will help you during the course these can include non academic skills like teamwork or time management say how your studies and extra activities developed these skills 22 unit 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 23, 'Period 6 / Writing
2 Think about what you would include in each paragraph and write some notes.
 Then compare your notes with a partner.
Notes for personal statement
 Paragraph 1:
Paragraph 2:
Paragraph 3:
3 Look at the suggestions for opening and closing sentences. Then discuss the questions
 below in pairs or small groups.
Possible opening sentences
 This is my personal statement in connection with the course.
 There are several reasons why I am applying for a course in …
 If you are wondering why I am applying for this course, I will explain.
Possible closing sentences
 I am looking forward to the experience of university / college life and the challenges of
 studying at this level.
 I hope the information I have given above is enough for you to accept me on the course.
 Studying on this course would be very exciting, so I will be disappointed if I am not accepted.
1 Which opening and closing sentence do you think is best?
 2 What is wrong with the others?
4 Write a first draft of your personal statement, using the opening and closing sentences
 in Activity 3, your notes and any other information from this Period and Period 5.
In this Unit you have learnt about:
 ▶▶ managing your time and dealing with stress
▶▶ time management and exam revision
▶▶ infinitive and -ing forms (revision)
▶▶ verbs that change meaning when followed by infinitive or -ing forms
▶▶ noun phrases made with on + noun
▶▶ writing personal statements
Unit 2 23');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 2 think about what you would include in each paragraph and write some notes then compare your notes with a partner notes for personal statement paragraph 1 paragraph 2 paragraph 3 3 look at the suggestions for opening and closing sentences then discuss the questions below in pairs or small groups possible opening sentences this is my personal statement in connection with the course there are several reasons why i am applying for a course in if you are wondering why i am applying for this course i will explain possible closing sentences i am looking forward to the experience of university college life and the challenges of studying at this level i hope the information i have given above is enough for you to accept me on the course studying on this course would be very exciting so i will be disappointed if i am not accepted 1 which opening and closing sentence do you think is best 2 what is wrong with the others 4 write a first draft of your personal statement using the opening and closing sentences in activity 3 your notes and any other information from this period and period 5 in this unit you have learnt about managing your time and dealing with stress time management and exam revision infinitive and ing forms revision verbs that change meaning when followed by infinitive or ing forms noun phrases made with on noun writing personal statements unit 2 23');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 24, '3
 UNIT
A funny thing happened
 1 Look at the pictures on the web page below. Then discuss in pairs what you think might be
 happening.
funny stories
FunnyStories.com
 If you’re looking for funny stories, this is the site for you, full of true, real-life
 stories posted by readers. You can search under these headings
 Coincidences (stories about strange, unexpected events and connections)
 Misunderstandings (stories about people getting the wrong idea)
 5 Unintended meanings (stories about saying things that aren’t quite what you mean)
 To give you a quick taste, here are three of our recent favourites.
A One day, I noticed that some bananas, which I had bought about a week
 before, were going brown. ‘Let’s make some banana cakes,’ I said to
 10 my six-year-old daughter, Fatima. It took quite a long time, but it kept
 Fatima busy and we had fun making them. When they were done, we
 tried one and it was actually delicious, so I suggested taking one to Mr
 Aziz, the old man who lives next door. When Mr Aziz opened the door,
 before I could say a word, Fatima told him: ‘We had some old bananas
 15 that were going bad, so instead of throwing them away we made them
into a cake for you. I hope you like it.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 unit a funny thing happened 1 look at the pictures on the web page below then discuss in pairs what you think might be happening funny stories funnystories com if you re looking for funny stories this is the site for you full of true real life stories posted by readers you can search under these headings coincidences stories about strange unexpected events and connections misunderstandings stories about people getting the wrong idea 5 unintended meanings stories about saying things that aren t quite what you mean to give you a quick taste here are three of our recent favourites a one day i noticed that some bananas which i had bought about a week before were going brown let s make some banana cakes i said to 10 my six year old daughter fatima it took quite a long time but it kept fatima busy and we had fun making them when they were done we tried one and it was actually delicious so i suggested taking one to mr aziz the old man who lives next door when mr aziz opened the door before i could say a word fatima told him we had some old bananas 15 that were going bad so instead of throwing them away we made them into a cake for you i hope you like it');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 24, 'B A couple of years ago, I was talking to an old school friend that I’d kept
 in touch with when she mentioned another person called Jan, who had
 been in the same class as us. Neither of us had heard from her, or even
 20 thought about her, for over ten years. I didn’t give the conversation
another thought until three days later, when I was working in London
 for two days. As I was travelling to the office, I saw a woman on the
 train. Our eyes met and we seemed to recognise each other. ‘Excuse
 me,’ she said, ‘but are you Susan?’ It was, of course, Jan. As it turned
 25 out, she was only visiting London for a few days and was about to return
to Italy, where she had lived for over five years.
C About three or four times a year, a company that I do some work for
 organises a day of meetings for those of us that work from home.
 They put us up in a hotel and it’s a good chance for colleagues who
 don’t meet that often to catch up with each other. The last time this
 30 happened, I arrived at the hotel quite late and went straight to bed.
The next morning, I walked into the breakfast room and saw my old
 colleague Dan, a short man with a bald head, standing with his back to
 me. ‘Good morning, Dan,’ I said, patting him on the head in a friendly
 way. Unfortunately, the man who turned to face me wasn’t Dan at all,
 35 but a complete stranger. To make things worse, he was a rather formal');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'b a couple of years ago i was talking to an old school friend that i d kept in touch with when she mentioned another person called jan who had been in the same class as us neither of us had heard from her or even 20 thought about her for over ten years i didn t give the conversation another thought until three days later when i was working in london for two days as i was travelling to the office i saw a woman on the train our eyes met and we seemed to recognise each other excuse me she said but are you susan it was of course jan as it turned 25 out she was only visiting london for a few days and was about to return to italy where she had lived for over five years c about three or four times a year a company that i do some work for organises a day of meetings for those of us that work from home they put us up in a hotel and it s a good chance for colleagues who don t meet that often to catch up with each other the last time this 30 happened i arrived at the hotel quite late and went straight to bed the next morning i walked into the breakfast room and saw my old colleague dan a short man with a bald head standing with his back to me good morning dan i said patting him on the head in a friendly way unfortunately the man who turned to face me wasn t dan at all 35 but a complete stranger to make things worse he was a rather formal');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 24, 'man who didn’t see the funny side of the situation. ‘I’m sorry to say that
 you may have made an error,’ he said.
You can post your own story by clicking the button below.
 POST YOUR OWN STORY BY CLICKING HERE READ MORE STORIES
24 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'man who didn t see the funny side of the situation i m sorry to say that you may have made an error he said you can post your own story by clicking the button below post your own story by clicking here read more stories 24 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 25, 'Period 1 / Reading and comprehension
2 Read the three stories on the web page. Then decide which heading each one should go under.
 1 coincidence
 2 misunderstanding
 3 unintended meaning
3 Match the words and phrases from the stories with their meanings.
WORDS AND PHRASES FROM STORIES MEANINGS
 1 kept in touch a without hair
 2 mentioned b immediately
 3 patting c said something about
 4 error d stayed in contact
 5 straight e someone you don’t know
 6 colleague f hitting gently
 7 bald g mistake
 8 stranger h someone you work with
4 Use the words and phrases in Activity 3 to complete the sentences below.
 1 While he was away, he with his family by email.
 2 Instead of stopping for a coffee, I went home.
 3 I remember she the name of a book yesterday, but I can’t remember the title.
 4 He looks older than he is because he’s almost completely .
 5 I’ve no idea who he was. He was just a .
 6 While I was my friend’s cat, it bit me.
 7 I see him every day, but he isn’t a friend of mine. He’s just a .
 8 It’s hard to speak another language without making a single .
5 Rewrite the sentences using the phrasal verbs in the box.
 catch up put up turn out
 Change the form of the verb if needed.
 1 I didn’t realise who she was at first, but we discovered that we’d been at school together.
 I didn’t realise who she was at first, but it that we’d been at school together.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 2 read the three stories on the web page then decide which heading each one should go under 1 coincidence 2 misunderstanding 3 unintended meaning 3 match the words and phrases from the stories with their meanings words and phrases from stories meanings 1 kept in touch a without hair 2 mentioned b immediately 3 patting c said something about 4 error d stayed in contact 5 straight e someone you don t know 6 colleague f hitting gently 7 bald g mistake 8 stranger h someone you work with 4 use the words and phrases in activity 3 to complete the sentences below 1 while he was away he with his family by email 2 instead of stopping for a coffee i went home 3 i remember she the name of a book yesterday but i can t remember the title 4 he looks older than he is because he s almost completely 5 i ve no idea who he was he was just a 6 while i was my friend s cat it bit me 7 i see him every day but he isn t a friend of mine he s just a 8 it s hard to speak another language without making a single 5 rewrite the sentences using the phrasal verbs in the box catch up put up turn out change the form of the verb if needed 1 i didn t realise who she was at first but we discovered that we d been at school together i didn t realise who she was at first but it that we d been at school together');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 25, '2 He was visiting the town for a few days, so I let him stay in my flat.
 He was visiting the town for a few days, so I him in my flat.
3 We hadn’t seen each other for years, so having a meal together was a good chance to talk about news
 and events.
 We hadn’t seen each other for years, so having a meal together was a good chance to
 with each other.
6 Discuss the questions in pairs or small groups.
 Which story do you think is the funniest? Which do you think is the strangest?
Unit 3 25');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 he was visiting the town for a few days so i let him stay in my flat he was visiting the town for a few days so i him in my flat 3 we hadn t seen each other for years so having a meal together was a good chance to talk about news and events we hadn t seen each other for years so having a meal together was a good chance to with each other 6 discuss the questions in pairs or small groups which story do you think is the funniest which do you think is the strangest unit 3 25');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 26, 'Period 2 / Reading and comprehension
1 Discuss the questions in pairs or small groups.
 1 Has anything like the following ever happened to you or someone you know?
 Tell your partner(s) about it.
 ▸ meeting someone you know in an unexpected place
 ▸ thinking about someone and getting a message from the same person soon afterwards
 ▸ talking to a stranger and finding that you share a birthday, a past experience or a friend
 2 Which of these opinions is closest to your own?
I think strange coincidences must I know coincidences often
 mean something. It’s hard to happen and they seem strange,
 explain why they happen so often. but they’re just part of normal life.
2 Read the text. Then complete the tasks on page 27.
We often hear people say, ‘It’s a small world, isn’t it?’ It’s usually when they’ve just experienced one of those
 strange coincidences that seem to happen in nearly everyone’s lives. You know the kind of thing: you’re on
 holiday in another country and you run into a person you know from home, even though neither of you knew
 that the other was going there too.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 discuss the questions in pairs or small groups 1 has anything like the following ever happened to you or someone you know tell your partner s about it meeting someone you know in an unexpected place thinking about someone and getting a message from the same person soon afterwards talking to a stranger and finding that you share a birthday a past experience or a friend 2 which of these opinions is closest to your own i think strange coincidences must i know coincidences often mean something it s hard to happen and they seem strange explain why they happen so often but they re just part of normal life 2 read the text then complete the tasks on page 27 we often hear people say it s a small world isn t it it s usually when they ve just experienced one of those strange coincidences that seem to happen in nearly everyone s lives you know the kind of thing you re on holiday in another country and you run into a person you know from home even though neither of you knew that the other was going there too');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 26, '5 People often think experiences like this are evidence of something mysterious happening, some kind of hidden
 plan outside our knowledge. The scientific explanation is less exciting, and perhaps that’s why some people are
 reluctant to accept it. Coincidences are events that unexpectedly happen at the same time for no clear reason,
 or finding an unexpected connection between seemingly random things or people. A very common example
 of the latter is talking to a complete stranger and finding that you have the same birthday. What are
 10 the chances of that happening?
Actually, the chances are better than you might think,
 and there’s a mathematical way to prove it. It has been
 calculated that the number of people you need to have a
 50% chance of two of them sharing a birthday is 23. And
 15 when there are 48 people in a room, the probability goes
up to 95%. To put it another way, if there are only 50 people
 reading these words (and I hope there are more!), one of them
 will almost certainly have the same birthday as me.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 people often think experiences like this are evidence of something mysterious happening some kind of hidden plan outside our knowledge the scientific explanation is less exciting and perhaps that s why some people are reluctant to accept it coincidences are events that unexpectedly happen at the same time for no clear reason or finding an unexpected connection between seemingly random things or people a very common example of the latter is talking to a complete stranger and finding that you have the same birthday what are 10 the chances of that happening actually the chances are better than you might think and there s a mathematical way to prove it it has been calculated that the number of people you need to have a 50 chance of two of them sharing a birthday is 23 and 15 when there are 48 people in a room the probability goes up to 95 to put it another way if there are only 50 people reading these words and i hope there are more one of them will almost certainly have the same birthday as me');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 26, 'The other part of the scientific explanation for coincidences is simply that
 20 there are so many events in people’s lives. Just think of the number of people
 that you have had any kind of connection with during your life. There are
 probably over 10,000, and the older you get, the more there will be. If you
 are the kind of person who talks to strangers, you will definitely come across
 coincidences. Basically, when you think about how complex our lives are,
 25 especially nowadays with the Internet, the only surprising thing is that
coincidences don’t happen more often.
26 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'the other part of the scientific explanation for coincidences is simply that 20 there are so many events in people s lives just think of the number of people that you have had any kind of connection with during your life there are probably over 10 000 and the older you get the more there will be if you are the kind of person who talks to strangers you will definitely come across coincidences basically when you think about how complex our lives are 25 especially nowadays with the internet the only surprising thing is that coincidences don t happen more often 26 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 27, 'Period 2 / Reading and comprehension
1 Replace the underlined parts of the sentences with words or phrases from the text. (The sentences are
 in the same order as the words and phrases in the text.)
 1 I was surprised to meet him by chance so far away from his home town.
2 She has a lot of things that she knows about this subject because she’s studied it for years.
3 Most people are not willing to answer questions about their age.
4 Of the two pieces of advice I’ve just given, the last one I mentioned is more important.
5 He didn’t expect to find his friend’s name by chance in the newspaper.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 replace the underlined parts of the sentences with words or phrases from the text the sentences are in the same order as the words and phrases in the text 1 i was surprised to meet him by chance so far away from his home town 2 she has a lot of things that she knows about this subject because she s studied it for years 3 most people are not willing to answer questions about their age 4 of the two pieces of advice i ve just given the last one i mentioned is more important 5 he didn t expect to find his friend s name by chance in the newspaper');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 27, '2 Choose the best answer to the questions. Circle A, B or C.
 1 According to the writer what do people mean when they say ‘It’s a small world.’?
 A We can communicate easily with people who are far away.
 B Strange events happen more often than you might expect.
 C People’s lives are more connected than they used to be.
 2 Why does the writer think some people don’t want to believe scientific explanations for strange
 coincidences?
 A They prefer a more exciting explanation.
 B They don’t trust what scientists say.
 C They misunderstand scientific ideas.
 3 If there are 30 people in a room, what is the probability that two of them have the same birthday?
 A 55% or more
 B 80% or more
 C 50% or less
 4 What is the writer’s conclusion about coincidences?
 A They probably have some meaning.
 B They don’t happen as often as we think.
 C They are not really surprising at all.
 5 What does the phrase the latter (line 9) refer to?
 A finding unexpected connections
 B events that happen unexpectedly
 C seemingly random things
3 Do an experiment to test the writer’s idea about shared birthdays.
 ▸ How many people are there in your class?
 ▸ Were any two (or more) people born on the same day?
Unit 3 27');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 choose the best answer to the questions circle a b or c 1 according to the writer what do people mean when they say it s a small world a we can communicate easily with people who are far away b strange events happen more often than you might expect c people s lives are more connected than they used to be 2 why does the writer think some people don t want to believe scientific explanations for strange coincidences a they prefer a more exciting explanation b they don t trust what scientists say c they misunderstand scientific ideas 3 if there are 30 people in a room what is the probability that two of them have the same birthday a 55 or more b 80 or more c 50 or less 4 what is the writer s conclusion about coincidences a they probably have some meaning b they don t happen as often as we think c they are not really surprising at all 5 what does the phrase the latter line 9 refer to a finding unexpected connections b events that happen unexpectedly c seemingly random things 3 do an experiment to test the writer s idea about shared birthdays how many people are there in your class were any two or more people born on the same day unit 3 27');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 28, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then answer the questions below.
Examples
 A I arrived at the hotel quite late and went straight to bed.
 B I was talking to an old school friend when she mentioned another person called Jan.
 C He fell while he was climbing the wall.
1 Which example shows two completed actions in the past?
 2 Which examples show one action that happened while another action was in progress?
 3 Which tense do we use for a) completed actions?
 b) uncompleted actions?
2 Complete the sentences with the correct tense of the verbs in brackets: past simple or
 past continuous.
 1 I him to come back later because I . (ask / work)
 2 He the right answer, but the teacher him.
 (give / not hear)
 3 Her mother her why she . (ask / cry)
 4 It while I to work. (rain / walk)
 5 She a taxi to the station and just in time. (take / arrive)
 6 While he around the room, he someone come in.
 (look / hear)
3 Work in pairs. Tell your partner about what you did after school yesterday. Include details,
 for example:
 ▸ where you went ▸ who was there when you arrived and what they were doing
 ▸ what the weather was like ▸ anyone who wasn’t there, and why not
 ▸ what time you got home ▸ what you did in the evening
4 Look at the examples. Then complete the rules.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then answer the questions below examples a i arrived at the hotel quite late and went straight to bed b i was talking to an old school friend when she mentioned another person called jan c he fell while he was climbing the wall 1 which example shows two completed actions in the past 2 which examples show one action that happened while another action was in progress 3 which tense do we use for a completed actions b uncompleted actions 2 complete the sentences with the correct tense of the verbs in brackets past simple or past continuous 1 i him to come back later because i ask work 2 he the right answer but the teacher him give not hear 3 her mother her why she ask cry 4 it while i to work rain walk 5 she a taxi to the station and just in time take arrive 6 while he around the room he someone come in look hear 3 work in pairs tell your partner about what you did after school yesterday include details for example where you went who was there when you arrived and what they were doing what the weather was like anyone who wasn t there and why not what time you got home what you did in the evening 4 look at the examples then complete the rules');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 28, 'Examples
 Coincidences are strange, unexpected connections.
 The two men are co-founders of the university.
 Misunderstandings happen when people get the wrong idea.
 Error has the same meaning as mistake.
Complete the rules
 1 We use the prefix to add the meaning of wrong(ly) or bad(ly).
 2 We use the prefix to add the meaning of with, together
 or at the same time.
28 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'examples coincidences are strange unexpected connections the two men are co founders of the university misunderstandings happen when people get the wrong idea error has the same meaning as mistake complete the rules 1 we use the prefix to add the meaning of wrong ly or bad ly 2 we use the prefix to add the meaning of with together or at the same time 28 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 29, 'Period 3 / Language and vocabulary study
5 Complete the sentences using the words in the box with either co- or mis- as prefixes.
 worker use behave operation pilot lead
 heard writer
1 She only gets angry when students in class.
 2 Please keep phone conversations quiet to avoid disturbing your s.
 3 Students sometimes words that look the same as a word in their own language but
 have a different meaning.
 4 Both their names are on the front of the book because they are the s.
 5 I thought he said he was from Australia, but I think I because he’s actually Austrian.
 6 often gets better results than everyone working alone to solve a problem.
 7 He flew the plane alone, without a .
 8 Information in adverts isn’t usually untrue, but it can people and give them the wrong idea.
Period 4 / Language and vocabulary study
1 Compare the examples. Then answer the question below.
Examples
 A Some guests left when Samir arrived.
 B Some guests were leaving when Samir arrived.
 C Some guests had left when Samir arrived.
Which sentence suggests that …
 1 Samir was perhaps late, so there were some people he didn’t meet?
 2 at the door Samir met some people leaving the party?
 3 some people were perhaps waiting for Samir to arrive before leaving or perhaps left because they
 didn’t want to talk to him?
2 Match the sentence beginnings 1–8 with their endings a–h.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 5 complete the sentences using the words in the box with either co or mis as prefixes worker use behave operation pilot lead heard writer 1 she only gets angry when students in class 2 please keep phone conversations quiet to avoid disturbing your s 3 students sometimes words that look the same as a word in their own language but have a different meaning 4 both their names are on the front of the book because they are the s 5 i thought he said he was from australia but i think i because he s actually austrian 6 often gets better results than everyone working alone to solve a problem 7 he flew the plane alone without a 8 information in adverts isn t usually untrue but it can people and give them the wrong idea period 4 language and vocabulary study 1 compare the examples then answer the question below examples a some guests left when samir arrived b some guests were leaving when samir arrived c some guests had left when samir arrived which sentence suggests that 1 samir was perhaps late so there were some people he didn t meet 2 at the door samir met some people leaving the party 3 some people were perhaps waiting for samir to arrive before leaving or perhaps left because they didn t want to talk to him 2 match the sentence beginnings 1 8 with their endings a h');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 29, '1 I felt much better a while the sun was shining.
 2 She found it hard to think clearly b when I’d finished reading it.
 3 As soon as I saw the photo c until she’d explained it twice.
 4 I took the book back to the library d that something strange was happening.
 5 When I told them about my mistake e when the loud music was playing.
 6 They didn’t really understand f after I’d taken the medicine.
 7 They decided to go for a walk g I recognised who it was.
 8 When I arrived I knew immediately h they all laughed.
Unit 3 29');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 i felt much better a while the sun was shining 2 she found it hard to think clearly b when i d finished reading it 3 as soon as i saw the photo c until she d explained it twice 4 i took the book back to the library d that something strange was happening 5 when i told them about my mistake e when the loud music was playing 6 they didn t really understand f after i d taken the medicine 7 they decided to go for a walk g i recognised who it was 8 when i arrived i knew immediately h they all laughed unit 3 29');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 30, 'Period 4 / Language and vocabulary study
3 Rewrite the sentences as single sentences, changing the tense of one verb and the order
 of the events if necessary. Use the word or phrase in brackets to join the two events.
 1 I left the key inside the house. I got home in the evening and realised the problem. (when)
 When I got home in the evening, I realised I had left the key inside the house.
 2 The bell rang. Everyone stopped working and left the building. (as soon as)
3 He rang me. It was in the middle of watching my favourite TV programme. (while)
4 His colleagues came to collect him. He was in the middle of eating his breakfast. (when)
5 I spent a long time studying this subject. I passed the exam easily. (because)
4 Look at the way the three past tenses work together in the examples. Then answer the
 question below.
Examples
 A One day I noticed that the bananas I had bought about a week before were going brown.
 B I was talking to an old school friend that I’d kept in touch with when she mentioned another person.
1 Which verb in each sentence does the main job of telling the story, and which two verbs give
 background information?
 2 What is the tense of the main verb?
 3 Which parts of the timelines below relate to which verbs? Label them.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 3 rewrite the sentences as single sentences changing the tense of one verb and the order of the events if necessary use the word or phrase in brackets to join the two events 1 i left the key inside the house i got home in the evening and realised the problem when when i got home in the evening i realised i had left the key inside the house 2 the bell rang everyone stopped working and left the building as soon as 3 he rang me it was in the middle of watching my favourite tv programme while 4 his colleagues came to collect him he was in the middle of eating his breakfast when 5 i spent a long time studying this subject i passed the exam easily because 4 look at the way the three past tenses work together in the examples then answer the question below examples a one day i noticed that the bananas i had bought about a week before were going brown b i was talking to an old school friend that i d kept in touch with when she mentioned another person 1 which verb in each sentence does the main job of telling the story and which two verbs give background information 2 what is the tense of the main verb 3 which parts of the timelines below relate to which verbs label them');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 30, '5 Complete the sentences with the correct tense of the verbs in brackets: past simple, past
 continuous or past perfect.
 1 While we , she someone who had been in our class
 when we were at school. (talk / mention)
 2 He got wet during his walk because it and he to
 take an umbrella. (rain / forget)
 3 The day before, I to phone him, so I gave him a quick call while I
 my breakfast. (promised / have)
 4 When I went in, everyone , probably because someone
 a joke. (laugh / just tell)
 5 I thought the dog because it someone outside, but
 there was nobody there. (bark / hear)
30 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 complete the sentences with the correct tense of the verbs in brackets past simple past continuous or past perfect 1 while we she someone who had been in our class when we were at school talk mention 2 he got wet during his walk because it and he to take an umbrella rain forget 3 the day before i to phone him so i gave him a quick call while i my breakfast promised have 4 when i went in everyone probably because someone a joke laugh just tell 5 i thought the dog because it someone outside but there was nobody there bark hear 30 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 31, 'Period 5 / Integrated skills
1 Look at the pictures. Then discuss the questions in pairs or small groups.
 1 What is happening in each picture?
 2 Who are the two people?
 3 What is the connection between the pictures?
2 Listen to Samira explaining what happened in the situation in Activity 1.
 What was the coincidence?
3 Listen again and number the sentences to show the correct order of events in the story.
 She went into the interview room.
 The interview carried on as normal.
 Samira picked it up and gave it back to him.
 She felt embarrassed.
 A man parked his car and opened the window.
 1 Samira walked to the interview.
 He didn’t say anything about what had happened before.
 He was smiling.
 She said something to the man.
 He asked her the normal questions.
 The man shook her hand and thanked her.
 Perhaps she got the job, but she doesn’t know yet.
 She went for a coffee.
 He dropped an empty sweet packet out of the car window.
 She recognised the man immediately.
Unit 3 31');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 look at the pictures then discuss the questions in pairs or small groups 1 what is happening in each picture 2 who are the two people 3 what is the connection between the pictures 2 listen to samira explaining what happened in the situation in activity 1 what was the coincidence 3 listen again and number the sentences to show the correct order of events in the story she went into the interview room the interview carried on as normal samira picked it up and gave it back to him she felt embarrassed a man parked his car and opened the window 1 samira walked to the interview he didn t say anything about what had happened before he was smiling she said something to the man he asked her the normal questions the man shook her hand and thanked her perhaps she got the job but she doesn t know yet she went for a coffee he dropped an empty sweet packet out of the car window she recognised the man immediately unit 3 31');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 32, 'Period 5 / Integrated skills
4 Write Samira’s story. (To make the story clear, be careful to use the correct tenses and join
 the events with simple time words like when, while and as soon as.)
Samira was going for an interview. While she was walking to the building, she
As soon as she went in, she
At the end,
Period 6 / Writing
1 Look at the picture. Then discuss the questions.
 1 What do you think has just happened?
 2 Why do you think the two men are surprised?
32 Unit 3');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 4 write samira s story to make the story clear be careful to use the correct tenses and join the events with simple time words like when while and as soon as samira was going for an interview while she was walking to the building she as soon as she went in she at the end period 6 writing 1 look at the picture then discuss the questions 1 what do you think has just happened 2 why do you think the two men are surprised 32 unit 3');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 33, 'Period 6 / Writing
2 Number the sentences in the correct order to make the story. (Look carefully at the
 underlined words and think about how they join the sentences together.)
One day at breakfast, Martin got a watch out of his pocket.
 Martin then told us that he’d found the watch on the same beach.
1 Some time ago, I was working at a school in the North of England.
 To prove this, he pointed to his initials on the back and told us he’d lost it on a beach the year before.
 So I invited him to stay with my family one summer.
 I met another teacher there called Martin and we became good friends.
 We were all amazed when he said it used to be his.
 My brother Tom was staying there too.
 Tom saw it and asked if he could have a closer look.
3 Write your own story about a strange coincidence or a misunderstanding. (It can be a true
 story about something that happened to you or someone you know, or a made-up story.)
 Before writing, think about these points:
 ▸ Who are the people in the story?
 ▸ What happened, where and when?
 ▸ How will you join the story together and what tenses will you use?
4 When you have finished, show your story to a partner and ask him/her to guess whether
 it’s true or made-up.
In this Unit you have learnt about:
 ▶▶ telling personal stories
▶▶ using three past tenses together in narratives
▶▶ using prefixes (co- and mis-)
▶▶ using time phrases and pronouns to make stories cohesive
▶▶ writing personal stories or anecdotes
Unit 3 33');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 2 number the sentences in the correct order to make the story look carefully at the underlined words and think about how they join the sentences together one day at breakfast martin got a watch out of his pocket martin then told us that he d found the watch on the same beach 1 some time ago i was working at a school in the north of england to prove this he pointed to his initials on the back and told us he d lost it on a beach the year before so i invited him to stay with my family one summer i met another teacher there called martin and we became good friends we were all amazed when he said it used to be his my brother tom was staying there too tom saw it and asked if he could have a closer look 3 write your own story about a strange coincidence or a misunderstanding it can be a true story about something that happened to you or someone you know or a made up story before writing think about these points who are the people in the story what happened where and when how will you join the story together and what tenses will you use 4 when you have finished show your story to a partner and ask him her to guess whether it s true or made up in this unit you have learnt about telling personal stories using three past tenses together in narratives using prefixes co and mis using time phrases and pronouns to make stories cohesive writing personal stories or anecdotes unit 3 33');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 34, 'PROGRESS TEST 1 (UNITS 1–3) Progress test 1 Period 1
Reading
 1 Read the text about routines. Choose the best title for each paragraph.
 (There is one more title than you need.)
 A The negative side of routine paragraph
 B Odd habits paragraph
 C Regular lives paragraph
 D Manage your time paragraph
 E Routine and memory paragraph
 F Who is the book for? paragraph
From its title, you might expect this to be another one of those ‘self-help’ books about time management, but
 people who read this book hoping for advice on how to change their lives might be disappointed. For anyone
 interested in how people think and act, though, it will be an interesting and sometimes surprising read.
The first part, which looks at the working methods of successful creative people like writers and artists, does
 5 have some general tips. The one thing that most of them share, for example, is having a regular working
 routine and keeping to it. Some perhaps take this a bit too far. The composer Beethoven used to start each day
 with a cup of strong coffee made with exactly sixty coffee beans, which he counted out personally. And there
 are stranger examples than that.
Most of us, of course, don’t go that far but, as the author discusses later, we depend on routines. Research has
 10 shown that most people need some regular structure in their lives. Society in general also needs routines,
 because without them transport wouldn’t be on time, schools and offices wouldn’t work, and so on.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 units 1 3 progress test 1 period 1 reading 1 read the text about routines choose the best title for each paragraph there is one more title than you need a the negative side of routine paragraph b odd habits paragraph c regular lives paragraph d manage your time paragraph e routine and memory paragraph f who is the book for paragraph from its title you might expect this to be another one of those self help books about time management but people who read this book hoping for advice on how to change their lives might be disappointed for anyone interested in how people think and act though it will be an interesting and sometimes surprising read the first part which looks at the working methods of successful creative people like writers and artists does 5 have some general tips the one thing that most of them share for example is having a regular working routine and keeping to it some perhaps take this a bit too far the composer beethoven used to start each day with a cup of strong coffee made with exactly sixty coffee beans which he counted out personally and there are stranger examples than that most of us of course don t go that far but as the author discusses later we depend on routines research has 10 shown that most people need some regular structure in their lives society in general also needs routines because without them transport wouldn t be on time schools and offices wouldn t work and so on');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 34, 'But there’s also evidence that routine can be bad for us, and that’s what the second part of the book looks
 at. Sometimes we need to break with our routines, because doing something new and different increases
 happiness. Obviously people can get bored if they do the same thing all the time, but there’s more to it than
 15 that. Routine also increases the feeling of time moving too quickly. When nothing new is happening, we
 simply don’t notice the weeks and months passing.
This, it seems, also partly explains why older people tend to forget things. They may think it’s a natural part of
 getting old, but it’s more likely that when the things we do have become fixed, we often don’t realise we’re
 doing them. So rather than forgetting what has happened, we actually didn’t notice in the first place.
2 Decide whether the statements are TRUE or FALSE.
 1 Some people might find the book’s title misleading. TRUE    FALSE
 2 The book has a lot of useful advice. TRUE    FALSE
 3 Time seems to pass faster when we’re doing the same thing every day. TRUE    FALSE
 4 Getting older is the main reason for forgetting things. TRUE    FALSE
34');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'but there s also evidence that routine can be bad for us and that s what the second part of the book looks at sometimes we need to break with our routines because doing something new and different increases happiness obviously people can get bored if they do the same thing all the time but there s more to it than 15 that routine also increases the feeling of time moving too quickly when nothing new is happening we simply don t notice the weeks and months passing this it seems also partly explains why older people tend to forget things they may think it s a natural part of getting old but it s more likely that when the things we do have become fixed we often don t realise we re doing them so rather than forgetting what has happened we actually didn t notice in the first place 2 decide whether the statements are true or false 1 some people might find the book s title misleading true false 2 the book has a lot of useful advice true false 3 time seems to pass faster when we re doing the same thing every day true false 4 getting older is the main reason for forgetting things true false 34');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 35, 'Progress test 1 Period 1
3 What do these words, highlighted in the text, refer to?
 1 them (line 5)
 2 it (line 6)
 3 which (line 7)
 4 them (line 11)
 5 They (line 17)
4 Answer the questions.
 1 What advice is given in the first part of the book?
 2 What benefit does breaking your routine bring?
 20/17 marks
Vocabulary/Language study Progress test 1 Period 2
1 Match the words in the box with their meanings below.
 stuck error participate impatient convinced colleague persevere
1 keep trying
 2 take part (in)
 3 someone you work with
 4 sure
 5 unable to move
 6 mistake
 7 unable to wait
2 Complete the sentences with the words in the box.
 point inevitable straight excuse reluctant factor optional
1 You don’t have to do this course. It’s .
 2 There’s no buying a new phone if the old one still works.
 3 I was to go out because I was very tired.
 4 It isn’t the only reason for his success, but it’s certainly one .
 5 Instead of playing football after school, he went home.
 6 I need to think of a good for being late.
 7 There’s nothing we can do to stop it happening; it’s .
35');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 1 3 what do these words highlighted in the text refer to 1 them line 5 2 it line 6 3 which line 7 4 them line 11 5 they line 17 4 answer the questions 1 what advice is given in the first part of the book 2 what benefit does breaking your routine bring 20 17 marks vocabulary language study progress test 1 period 2 1 match the words in the box with their meanings below stuck error participate impatient convinced colleague persevere 1 keep trying 2 take part in 3 someone you work with 4 sure 5 unable to move 6 mistake 7 unable to wait 2 complete the sentences with the words in the box point inevitable straight excuse reluctant factor optional 1 you don t have to do this course it s 2 there s no buying a new phone if the old one still works 3 i was to go out because i was very tired 4 it isn t the only reason for his success but it s certainly one 5 instead of playing football after school he went home 6 i need to think of a good for being late 7 there s nothing we can do to stop it happening it s 35');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 36, 'Progress test 1 Period 2
3 Match words 1–5 with a–e in the box to make fixed phrases. Then use the
 phrases to complete the sentences.
1 high a course
 2 like b zone
 3 unintended c priority
 4 comfort d minded
 5 foundation e meanings
1 If you’re stuck in a routine, you need to leave your .
 2 He did a before starting university.
 3 Joining a club is a good way to meet - people.
 4 Making lots of money isn’t a very for him.
 5 It can be funny when people say things with .
4 Complete the sentences with the prepositions in the box.
 on into in with about on
1 I was surprised when I ran an old friend of mine yesterday.
 2 That was no accident. I’m sure he did it purpose.
 3 While he was away we kept touch by email.
 4 There were a lot of products show and I didn’t know which one to buy.
 5 I caught up a lot of old friends at the party.
 6 There are various things that young people worry .
5 Circle the correct tense to complete the sentences.
 1 I read / am reading a really interesting book at the moment.
 2 A lot of people think the new building looks / is looking ugly.
 3 I have / am having my breakfast, so I’ll call you back in ten minutes.
 4 I can’t understand what the writer means / is meaning.
 5 You should stop for a rest. You’ve driven / been driving for four hours.
 6 I only started this book yesterday and I’ve already read / been reading 150 pages.
 7 His eyes are tired because he’s played / been playing computer games for three hours.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 2 3 match words 1 5 with a e in the box to make fixed phrases then use the phrases to complete the sentences 1 high a course 2 like b zone 3 unintended c priority 4 comfort d minded 5 foundation e meanings 1 if you re stuck in a routine you need to leave your 2 he did a before starting university 3 joining a club is a good way to meet people 4 making lots of money isn t a very for him 5 it can be funny when people say things with 4 complete the sentences with the prepositions in the box on into in with about on 1 i was surprised when i ran an old friend of mine yesterday 2 that was no accident i m sure he did it purpose 3 while he was away we kept touch by email 4 there were a lot of products show and i didn t know which one to buy 5 i caught up a lot of old friends at the party 6 there are various things that young people worry 5 circle the correct tense to complete the sentences 1 i read am reading a really interesting book at the moment 2 a lot of people think the new building looks is looking ugly 3 i have am having my breakfast so i ll call you back in ten minutes 4 i can t understand what the writer means is meaning 5 you should stop for a rest you ve driven been driving for four hours 6 i only started this book yesterday and i ve already read been reading 150 pages 7 his eyes are tired because he s played been playing computer games for three hours');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 36, '6 Complete the sentences with the correct form of the verbs in brackets: to + infinitive
 or -ing form.
 1 Thank you for agreeing me with this work. (help)
 2 I enjoy TV, but tonight I’d like something different. (watch / do)
 3 They wouldn’t stop , but they promised more quietly. (talk / speak)
 4 ‘Did you remember the tickets?’ (bring)
 ‘Yes, I remember them in my pocket before we left. (put)
36');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '6 complete the sentences with the correct form of the verbs in brackets to infinitive or ing form 1 thank you for agreeing me with this work help 2 i enjoy tv but tonight i d like something different watch do 3 they wouldn t stop but they promised more quietly talk speak 4 did you remember the tickets bring yes i remember them in my pocket before we left put 36');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 37, 'Progress test 1 Period 2
7 Complete the sentences with the correct tense of the verbs in brackets: past simple,
 past continuous or past perfect.
 I needed to be at work early this morning because there was some work that I (1)
 (not finish) the day before. Unfortunately, just as I (2) (leave) the house, the phone
 (3) (ring). It was my mother. After talking to her, I (4) (run)
 to the bus stop, but the bus (5) (already go).
 25/23 marks
Writing Progress test 1 Period 3
1 Write a paragraph (100–150 words) about your favourite school subject. Include the
 following information.
 ▸ What subjects you are learning at school this year
 ▸ Which ones you like best and are most interested in
 ▸ Why you like the subject
 ▸ How long you have been studying the subject
 ▸ Which area of the subject you find most interesting
 ▸ What you would like to do with the subject in the future
5 marks
37');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 1 period 2 7 complete the sentences with the correct tense of the verbs in brackets past simple past continuous or past perfect i needed to be at work early this morning because there was some work that i 1 not finish the day before unfortunately just as i 2 leave the house the phone 3 ring it was my mother after talking to her i 4 run to the bus stop but the bus 5 already go 25 23 marks writing progress test 1 period 3 1 write a paragraph 100 150 words about your favourite school subject include the following information what subjects you are learning at school this year which ones you like best and are most interested in why you like the subject how long you have been studying the subject which area of the subject you find most interesting what you would like to do with the subject in the future 5 marks 37');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 38, '4
 UNIT
The shrinking world
 1 Discuss the questions in pairs or small groups.
 1 The title of this Unit suggests that the world is getting
 smaller (shrinking). In what ways might this be true?
 2 What is the picture saying about this idea?
2 Read the two texts quickly. Then answer the questions.
 1 Which text gives evidence to show how young people communicate?
 2 Which text is about personal feelings?
 3 Which text includes a list of concerns?
 4 Which text suggests that we shouldn’t worry about young people’s use of technology?
MODERN LIVING | COMMUNICATION
Communication
 today TEXT B');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 unit the shrinking world 1 discuss the questions in pairs or small groups 1 the title of this unit suggests that the world is getting smaller shrinking in what ways might this be true 2 what is the picture saying about this idea 2 read the two texts quickly then answer the questions 1 which text gives evidence to show how young people communicate 2 which text is about personal feelings 3 which text includes a list of concerns 4 which text suggests that we shouldn t worry about young people s use of technology modern living communication communication today text b');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 38, '1 Like it or not, today’s young people are
 the connected generation. A recent study
 in the US found that nearly a quarter of
 teenagers use social media sites at least
 ten times a day and 75% own mobile
 phones. Texting is now the main form of
 communication for young people. The
 figures obviously vary between countries,
 but the one thing we can predict is that
 they will continue to rise.
 TEXT A
 2 Inevitably, this has led to panic among
 1 As a parent, I’m becoming increasingly
 parents, teachers and other adults. But
 worried about the effect communications
 are these fears justified? Not according to
 technology is having on young people.
 Dr Amy Lehane, who has studied exactly
 My fourteen-year-old son seems to spend
 how young people are using technology.
 hours every day texting or chatting online,
 ‘If you look back,’ she says, ‘you find the
 or updating his social media page. He says
 same panic reaction from older people to
 he’s going to do his homework, but an
 the growth of the telephone or television.
 hour or two later still hasn’t started it, and
 Often it comes from a fear of something
 I can’t help feeling that he’s wasting so
 they don’t understand, but our research
 much time on this instead of doing useful
 indicates that young people are quite
 things, or even just being with his friends
 capable of telling the difference between
 and communicating with real people.
 the online world and the real world, or
 2 Is all this texting affecting young people’s between the types of language used for
 ability to use language properly? Is there texts and job applications. They’re also
 a danger that they could become addicted very aware of the possible negative effects
 to technology? What potential dangers are of technology: they know, for example,
 out there in the online world? I don’t know that it’s not a good idea to post a message
 enough about these new technologies to like ‘I’m having a party next Saturday’ on
 be able to answer questions like these. a public site.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 like it or not today s young people are the connected generation a recent study in the us found that nearly a quarter of teenagers use social media sites at least ten times a day and 75 own mobile phones texting is now the main form of communication for young people the figures obviously vary between countries but the one thing we can predict is that they will continue to rise text a 2 inevitably this has led to panic among 1 as a parent i m becoming increasingly parents teachers and other adults but worried about the effect communications are these fears justified not according to technology is having on young people dr amy lehane who has studied exactly my fourteen year old son seems to spend how young people are using technology hours every day texting or chatting online if you look back she says you find the or updating his social media page he says same panic reaction from older people to he s going to do his homework but an the growth of the telephone or television hour or two later still hasn t started it and often it comes from a fear of something i can t help feeling that he s wasting so they don t understand but our research much time on this instead of doing useful indicates that young people are quite things or even just being with his friends capable of telling the difference between and communicating with real people the online world and the real world or 2 is all this texting affecting young people s between the types of language used for ability to use language properly is there texts and job applications they re also a danger that they could become addicted very aware of the possible negative effects to technology what potential dangers are of technology they know for example out there in the online world i don t know that it s not a good idea to post a message enough about these new technologies to like i m having a party next saturday on be able to answer questions like these a public site');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 39, 'Period 1 / Reading and comprehension
3 Complete the definitions with words from the texts.
 1 If you are to something, you can’t stop yourself from doing it. (Text A, paragraph 2)
 2 A problem isn’t a problem yet, but might become one in the future. (Text A, paragraph 2)
 3 If things , they are different in different situations. (Text B, paragraph 1)
 4 If an action or idea is , it is the correct thing to do or believe. (Text B, paragraph 2)
 5 A feeling of happens when we stop thinking properly because we are frightened.
 (Text B, paragraph 2)
6 is what you feel when you are afraid. (Text B, paragraph 2)
 7 If you are of doing something, you have the necessary ability to do it. (Text B, paragraph 2)
4 Read the texts again. Then decide which of the two writers is most likely to have the
 opinions below.
1 I feel as if changes are The writer of Text
 happening too fast for me.
2 We should learn to trust The writer of Text
 young people more.
3 There are reasons to be The writer of Text
 positive about the future.
4 Things were different The writer of Text
 when I was young.
5 Discuss the question in pairs.
 Why is it not a good idea to post a message like ‘I’m having a party next Saturday’ on a public site?
 What might happen?
6 Do a poll of your class by answering the questions below.
 ▸ Which is the most popular method of communicating with friends?
▸ Which is the most popular social media site?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 3 complete the definitions with words from the texts 1 if you are to something you can t stop yourself from doing it text a paragraph 2 2 a problem isn t a problem yet but might become one in the future text a paragraph 2 3 if things they are different in different situations text b paragraph 1 4 if an action or idea is it is the correct thing to do or believe text b paragraph 2 5 a feeling of happens when we stop thinking properly because we are frightened text b paragraph 2 6 is what you feel when you are afraid text b paragraph 2 7 if you are of doing something you have the necessary ability to do it text b paragraph 2 4 read the texts again then decide which of the two writers is most likely to have the opinions below 1 i feel as if changes are the writer of text happening too fast for me 2 we should learn to trust the writer of text young people more 3 there are reasons to be the writer of text positive about the future 4 things were different the writer of text when i was young 5 discuss the question in pairs why is it not a good idea to post a message like i m having a party next saturday on a public site what might happen 6 do a poll of your class by answering the questions below which is the most popular method of communicating with friends which is the most popular social media site');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 39, '▸ How many hours a day does the average student spend on these sites or on exchanging messages
 with friends?
How similar are the results from your class to the results of the US study in Text B?
Unit 4 39');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'how many hours a day does the average student spend on these sites or on exchanging messages with friends how similar are the results from your class to the results of the us study in text b unit 4 39');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 40, 'Period 2 / Reading and comprehension
1 Read the article quickly. Then answer the question below.
 Is the writer’s idea of the effect of communications technology on society …
 A mostly negative?
 B mostly positive?
 C about half and half?
It isn’t hard to explain why parents, teachers and older people in general get so concerned about the
 negative effects of young people’s use of communications technology. They may be motivated by a
 wish to protect their children from harm or to control them, but throughout history older generations
 have always tried to put limits on the behaviour of the young.
5 The only difference now is that the Internet is such a powerful force, and older people generally don’t
 really understand this new world of social media and instant communication, so they’re unable to
 control it. And the situation is changing so fast that the gap in their knowledge is widening all the time.
In a similar way, governments, even in democratic countries, like to put limits on people’s behaviour.
 After all, it’s a large part of what governments are about. They may have more technological knowledge
 10 than the average parent, but the spread of social media sites and communications apps like Twitter and
WhatsApp is making it harder and harder for them to control what their citizens are saying and doing.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 read the article quickly then answer the question below is the writer s idea of the effect of communications technology on society a mostly negative b mostly positive c about half and half it isn t hard to explain why parents teachers and older people in general get so concerned about the negative effects of young people s use of communications technology they may be motivated by a wish to protect their children from harm or to control them but throughout history older generations have always tried to put limits on the behaviour of the young 5 the only difference now is that the internet is such a powerful force and older people generally don t really understand this new world of social media and instant communication so they re unable to control it and the situation is changing so fast that the gap in their knowledge is widening all the time in a similar way governments even in democratic countries like to put limits on people s behaviour after all it s a large part of what governments are about they may have more technological knowledge 10 than the average parent but the spread of social media sites and communications apps like twitter and whatsapp is making it harder and harder for them to control what their citizens are saying and doing');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 40, 'Clearly, this isn’t always a positive trend, but what we can say for sure is that new information and
 communications technologies are a force for social change and economic development, especially
 in poorer countries without a reliable traditional phone network. The World Bank has calculated that
 15 in countries like this, a 10% increase in high-speed Internet connections leads to a 1.3% increase in
economic growth. It is, they say, ‘the single most powerful way to extend economic opportunities and
 services to millions of people, especially in remote areas’.
A recent headline on the BBC website asked: ‘Could Ramallah become an Arab World technology
 hub?’ The article went on to show how young Palestinians are starting small technology companies
 20 that could help the Palestinian economy to break free from the restrictions placed on it by the Israeli
occupation. As one interviewee explains: ‘This is what is good about technology: it breaks the borders.
 A person with a laptop can work in the worst situations; he can work from his home and interact with
 the global community, without a passport and despite the occupation. It is limitless.’
40 Unit 4');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'clearly this isn t always a positive trend but what we can say for sure is that new information and communications technologies are a force for social change and economic development especially in poorer countries without a reliable traditional phone network the world bank has calculated that 15 in countries like this a 10 increase in high speed internet connections leads to a 1 3 increase in economic growth it is they say the single most powerful way to extend economic opportunities and services to millions of people especially in remote areas a recent headline on the bbc website asked could ramallah become an arab world technology hub the article went on to show how young palestinians are starting small technology companies 20 that could help the palestinian economy to break free from the restrictions placed on it by the israeli occupation as one interviewee explains this is what is good about technology it breaks the borders a person with a laptop can work in the worst situations he can work from his home and interact with the global community without a passport and despite the occupation it is limitless 40 unit 4');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 41, 'Period 2 / Reading and comprehension
2 Match the words from the text with their meanings.
 WORDS FROM THE TEXT MEANINGS
 1 motivated a limits
 2 citizens b system of connections
 3 trend c dividing lines
 4 network d difficult to get to
 5 hub e caused or encouraged
 6 restrictions f people who live in a country
 7 remote g central point
 8 borders h movement, fashion or change
3 Use the words in Activity 2 to complete the sentences below.
 1 There are on how many books you can borrow from the library.
 2 Most companies are by the need to make a profit.
 3 A government’s first duty is to protect its .
 4 During our train journey we crossed four international .
 5 There is a towards smaller and smaller telephones.
 6 I think there’s a problem with the phone because I can’t make any calls.
 7 The capital city is a for road and rail travel to the rest of the country.
 8 He lives in a house, far away from the nearest town.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 2 match the words from the text with their meanings words from the text meanings 1 motivated a limits 2 citizens b system of connections 3 trend c dividing lines 4 network d difficult to get to 5 hub e caused or encouraged 6 restrictions f people who live in a country 7 remote g central point 8 borders h movement fashion or change 3 use the words in activity 2 to complete the sentences below 1 there are on how many books you can borrow from the library 2 most companies are by the need to make a profit 3 a government s first duty is to protect its 4 during our train journey we crossed four international 5 there is a towards smaller and smaller telephones 6 i think there s a problem with the phone because i can t make any calls 7 the capital city is a for road and rail travel to the rest of the country 8 he lives in a house far away from the nearest town');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 41, '4 Read the article again. Then decide whether the statements below are TRUE or FALSE
 according to the text. If there isn’t enough information to decide, choose DOESN’T SAY.
 1 The reasons why adults try to control young people are always the same.
 TRUE   FALSE   DOESN’T SAY
 2 In future, it is likely to be more difficult for older people to control young people’s use of technology.
 TRUE   FALSE   DOESN’T SAY
 3 Governments use technology to check their citizens’ actions.
 TRUE   FALSE   DOESN’T SAY
 4 New communications technology plays an important part in economic development.
 TRUE   FALSE   DOESN’T SAY
 5 Palestine will probably become an important place for technological change.
 TRUE   FALSE   DOESN’T SAY
5 Discuss the question in pairs or small groups.
 What good or bad effects will new communications technology have on society in the future?
People won’t spend as People living in remote areas
 much time meeting and will be able to communicate
 talking to each other. and get information easily.
Unit 4 41');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 read the article again then decide whether the statements below are true or false according to the text if there isn t enough information to decide choose doesn t say 1 the reasons why adults try to control young people are always the same true false doesn t say 2 in future it is likely to be more difficult for older people to control young people s use of technology true false doesn t say 3 governments use technology to check their citizens actions true false doesn t say 4 new communications technology plays an important part in economic development true false doesn t say 5 palestine will probably become an important place for technological change true false doesn t say 5 discuss the question in pairs or small groups what good or bad effects will new communications technology have on society in the future people won t spend as people living in remote areas much time meeting and will be able to communicate talking to each other and get information easily unit 4 41');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 42, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then complete the grammar rules.
Examples
 Young Palestinians are starting small technology companies that could / might / may
 help the Palestinian economy.
 We can’t make any plans yet because he might / may not come.
 The one thing we can predict is that the figures will continue to rise in future.
 We won’t be in time now. It’s too late.
Complete the grammar rules
 1 We use the modal verbs , and to say that
 something is possible.
 2 When we make negative statements about possibility, we can’t use .
 3 We use as a modal verb when we are certain about a future event.
 4 (Reminder) The negative form of will is .
2 Complete the sentences with a modal verb of possibility get find
 and the infinitive form of a verb in the box. not happen
 1 If we run, we still the train. At least we can try. catch improve
 2 Don’t worry. I’m sure the economic situation soon.
 3 There’s no point worrying about it. It .
 4 Just try it. You that it’s easier than you thought. Who knows?
 5 You obviously the job if you don’t apply for it.
3 Look at the examples showing ways of making statements about the future more or less
 certain. Then answer the questions below.
Examples
 He has all the right qualifications, so he could / might / may well get the job.
 I’m not sure yet, but I’ll probably catch the 9.30 train.
 The company probably won’t accept her application since she doesn’t have all
 the required qualifications.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then complete the grammar rules examples young palestinians are starting small technology companies that could might may help the palestinian economy we can t make any plans yet because he might may not come the one thing we can predict is that the figures will continue to rise in future we won t be in time now it s too late complete the grammar rules 1 we use the modal verbs and to say that something is possible 2 when we make negative statements about possibility we can t use 3 we use as a modal verb when we are certain about a future event 4 reminder the negative form of will is 2 complete the sentences with a modal verb of possibility get find and the infinitive form of a verb in the box not happen 1 if we run we still the train at least we can try catch improve 2 don t worry i m sure the economic situation soon 3 there s no point worrying about it it 4 just try it you that it s easier than you thought who knows 5 you obviously the job if you don t apply for it 3 look at the examples showing ways of making statements about the future more or less certain then answer the questions below examples he has all the right qualifications so he could might may well get the job i m not sure yet but i ll probably catch the 9 30 train the company probably won t accept her application since she doesn t have all the required qualifications');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 42, '1 What word do we add to make could, might or may more certain?
 2 What word do we add to make will less certain?
4 Add the words or phrases in the box to the line in the correct order.
 might / may not probably won’t will probably
 may / might / could may / might / could well
0% 50% 100%
won’t may/might/could will
42 Unit 4');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 what word do we add to make could might or may more certain 2 what word do we add to make will less certain 4 add the words or phrases in the box to the line in the correct order might may not probably won t will probably may might could may might could well 0 50 100 won t may might could will 42 unit 4');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 43, 'Period 3 / Language and vocabulary study
5 Change the sentences so they make sense by choosing the correct part of the sentence.
 1 I can’t be sure, but this idea will/ will probably solve the problem.
 I can’t be sure, but this idea will probably solve the problem
 2 We might/ might well get there on time, but I don’t think so.
3 She’s better than most of the others, so she may well/ may not win the prize.
4 I probably won’t/ ‘ll go shopping this afternoon. There are several things we need.
5 He’s quite unpopular, so he could/ probably won’t win the election.
Period 4 / Language and vocabulary study
1 Look at the examples of how we use will. Then match them with their meanings 1–4.
Examples
 A Researchers predict that the figures will continue to rise in future.
 B The next flight to arrive will be the 732 from London.
 C There’s nothing on TV, so I think I’ll go to bed.
 D Don’t worry. I’ll help you solve the problem.
1 giving new information to the public about a future event (announcing)
 2 confidently predicting or expecting that something is certain
 3 making an offer
 4 talking about something you’ve just decided
2 Complete the sentences with will (or ’ll) and the verbs in the box. Then write 1, 2, 3 or 4
 after each sentence to show which meaning from Activity 1 indicates.
 find visit walk take help begin');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 5 change the sentences so they make sense by choosing the correct part of the sentence 1 i can t be sure but this idea will will probably solve the problem i can t be sure but this idea will probably solve the problem 2 we might might well get there on time but i don t think so 3 she s better than most of the others so she may well may not win the prize 4 i probably won t ll go shopping this afternoon there are several things we need 5 he s quite unpopular so he could probably won t win the election period 4 language and vocabulary study 1 look at the examples of how we use will then match them with their meanings 1 4 examples a researchers predict that the figures will continue to rise in future b the next flight to arrive will be the 732 from london c there s nothing on tv so i think i ll go to bed d don t worry i ll help you solve the problem 1 giving new information to the public about a future event announcing 2 confidently predicting or expecting that something is certain 3 making an offer 4 talking about something you ve just decided 2 complete the sentences with will or ll and the verbs in the box then write 1 2 3 or 4 after each sentence to show which meaning from activity 1 indicates find visit walk take help begin');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 43, '1 Please take your seats. This evening’s concert in five minutes.
 2 It’s no problem. If we miss the bus, we .
 3 The government has announced that the President Russia next month.
 4 Those bags look heavy. I you carry them if you like.
 5 I’m sure scientists a solution to the problem of climate change.
 6 It’s too late to post it, so I it there myself tomorrow.
Unit 4 43');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 please take your seats this evening s concert in five minutes 2 it s no problem if we miss the bus we 3 the government has announced that the president russia next month 4 those bags look heavy i you carry them if you like 5 i m sure scientists a solution to the problem of climate change 6 it s too late to post it so i it there myself tomorrow unit 4 43');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 44, 'Period 4 / Language and vocabulary study
3 Look at the examples of two more ways to talk about the future: the present continuous
 tense and going to (do). Then answer the questions.
Examples
 I’m having a party next Saturday.
 He says he’s going to do his homework.
 That wall doesn’t look safe. It’s going to fall over one day.
1 Which form do we use when we have some evidence to make us certain?
 2 Which form do we use to talk about things that are arranged?
 3 Which form do we use to talk about things that we intend or have decided to do (but are not
 necessarily completely arranged)?
4 Complete the sentences using going to or the present continuous tense with the verbs
 in brackets.
 1 You’d better take an umbrella. The weather forecast says it . (rain)
 2 Sorry I can’t see you this afternoon. I tennis with Ziad. (play)
 3 If he gets to university, he Literature. (study)
 4 She to Cairo next week. The plane ticket is already booked. (travel)
 5 He’s taken his shoes off. I think he into the water. (jump)
 6 She always says she early, but she’s always late. (arrive)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 3 look at the examples of two more ways to talk about the future the present continuous tense and going to do then answer the questions examples i m having a party next saturday he says he s going to do his homework that wall doesn t look safe it s going to fall over one day 1 which form do we use when we have some evidence to make us certain 2 which form do we use to talk about things that are arranged 3 which form do we use to talk about things that we intend or have decided to do but are not necessarily completely arranged 4 complete the sentences using going to or the present continuous tense with the verbs in brackets 1 you d better take an umbrella the weather forecast says it rain 2 sorry i can t see you this afternoon i tennis with ziad play 3 if he gets to university he literature study 4 she to cairo next week the plane ticket is already booked travel 5 he s taken his shoes off i think he into the water jump 6 she always says she early but she s always late arrive');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 44, '5 Discuss in pairs these questions about the future.
 1 What are you going to do this evening / tomorrow / at the weekend?
 (Think about things you’ve decided to do, but not arranged.)
 2 What are you doing at the weekend / next week / next month?
 (Think about things you’ve arranged, either on paper or by talking to another person.)
 3 What do you think tomorrow’s weather will be like?
 (How sure are you? Do you have any evidence about what it is going to be like?)
 4 What future developments will there be in the field of communications technology?
 (How sure are you that these things will happen?)
I’m going to watch my
 favourite programme on I’m meeting some friends
 TV tonight. at the weekend and we’re
 going to the cinema.
Someone told me it’s going
 to be sunny tomorrow.
44 Unit 4');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 discuss in pairs these questions about the future 1 what are you going to do this evening tomorrow at the weekend think about things you ve decided to do but not arranged 2 what are you doing at the weekend next week next month think about things you ve arranged either on paper or by talking to another person 3 what do you think tomorrow s weather will be like how sure are you do you have any evidence about what it is going to be like 4 what future developments will there be in the field of communications technology how sure are you that these things will happen i m going to watch my favourite programme on i m meeting some friends tv tonight at the weekend and we re going to the cinema someone told me it s going to be sunny tomorrow 44 unit 4');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 45, 'Period 5 / Integrated skills
1 Look at the advice about making a questionnaire (a list of questions for doing a poll
 or study). Then add the headings below in the correct places.
 A Plan the questionnaire
 B Think about the questions
 C Test your questionnaire
 D Think ahead
1
▸ What do you want to achieve?
 ▸ How easy will it be to analyse the information you get?
 ▸ Who is your questionnaire aimed at?
2
▸ How long will it be? (Shorter is better.)
 ▸ Are the questions in a sensible order?
 (Moving from general to particular is best.)
3
▸ Will they give you the information you want?
 ▸ Are they simple and clear?
 ▸ Can they be answered by everyone?
4
▸ Does it work as you expected?
 ▸ Is there anything you need to change or add?
2 Listen to two people discussing a questionnaire.
 What is the questionnaire about?
Unit 4 45');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 look at the advice about making a questionnaire a list of questions for doing a poll or study then add the headings below in the correct places a plan the questionnaire b think about the questions c test your questionnaire d think ahead 1 what do you want to achieve how easy will it be to analyse the information you get who is your questionnaire aimed at 2 how long will it be shorter is better are the questions in a sensible order moving from general to particular is best 3 will they give you the information you want are they simple and clear can they be answered by everyone 4 does it work as you expected is there anything you need to change or add 2 listen to two people discussing a questionnaire what is the questionnaire about unit 4 45');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 46, 'Period 5 / Integrated skills
3 Listen again and complete the finished questionnaire with words or phrases from
 the conversation.
Which (1) do you fall into?
14–20     21–35    36–49    50–65    66+
(2) :
......................................................................................................................................................................................................
(3) do you shop at a supermarket?
Never     Once or twice a month    Every week     More than once a week
Which of these would make you choose a certain shop?
 [Please (4) any that (5) .]
Low prices    Good quality    Near my home    Easy parking
(6) : ...................................................................................................................................................
Please (7) .
4 Read the analysis of the results of the questionnaire. Then complete it with the words in
 the box.
 likely combination reasons tend majority conclusion habits connection
We asked fifty people how often they used supermarkets and why they chose particular shops. We also
 asked about their age group and occupation to see if there was any (1) between these and
 their shopping (2) .');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 3 listen again and complete the finished questionnaire with words or phrases from the conversation which 1 do you fall into 14 20 21 35 36 49 50 65 66 2 3 do you shop at a supermarket never once or twice a month every week more than once a week which of these would make you choose a certain shop please 4 any that 5 low prices good quality near my home easy parking 6 please 7 4 read the analysis of the results of the questionnaire then complete it with the words in the box likely combination reasons tend majority conclusion habits connection we asked fifty people how often they used supermarkets and why they chose particular shops we also asked about their age group and occupation to see if there was any 1 between these and their shopping 2');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 46, 'It seemed from the results that younger people used supermarkets less often than older people, and that
 they were less (3) to choose a shop because of easy parking. The obvious (4)
 from this is that older people use their cars more often for shopping because they (5) to
 buy more items per visit.
A person’s occupation had some effect on how often they used supermarkets: people who worked long
 hours tended to shop at supermarkets once per week (or less often). However, it did not appear to affect
 their (6) for choosing shops.
It is perhaps not surprising that a large (7) of people of all ages and occupations chose
 shops because of low prices. However, nearly half were more interested in good quality, while several
 people chose both price and quality, which is obviously a (8) that nearly all of us would
 look for.
46 Unit 4');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'it seemed from the results that younger people used supermarkets less often than older people and that they were less 3 to choose a shop because of easy parking the obvious 4 from this is that older people use their cars more often for shopping because they 5 to buy more items per visit a person s occupation had some effect on how often they used supermarkets people who worked long hours tended to shop at supermarkets once per week or less often however it did not appear to affect their 6 for choosing shops it is perhaps not surprising that a large 7 of people of all ages and occupations chose shops because of low prices however nearly half were more interested in good quality while several people chose both price and quality which is obviously a 8 that nearly all of us would look for 46 unit 4');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 47, 'Period 6 / Writing
1 Work in small groups. Plan your own questionnaire.
 Choose one of these topics:
 ▸ Use of communications technology and social media
 ▸ School subjects and study habits
 Discuss these points:
 ▸ What information you want to find out
 ▸ What type of questions will give you the information you need
2 Write the questions for your questionnaire.
 Make sure that the questions are clear and simple. Each student in the group should have their own copy
 of the same questionnaire. To help you, here are some examples of question types.
Open
 What is your opinion of this website?
 Closed
Do you own a smartphone?
 YES
 NO
 Submit
Multiple choice
 Ordering Which of these do you use for studying?
 Please put these reasons in order of (Please tick any that apply) (Select more than one response)
 importance for you. Library books TV
 (1 = most important, 6 = least important) Internet Newspapers
3 When you have finished writing your questionnaires, exchange them with other groups
 and answer the ones you receive.
4 Collect your questionnaires from everyone who has completed one and analyse the results.
 1 What are the main trends?
 2 What conclusions can you come to?
5 Write three or four sentences as a summary of your results.
In this Unit you have learnt about:
 ▶▶ communications technology
▶▶ modal verbs of probability (could / might / may and will)
▶▶ expressing different levels of certainty
▶▶ different uses of will as a modal verb or future form');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 1 work in small groups plan your own questionnaire choose one of these topics use of communications technology and social media school subjects and study habits discuss these points what information you want to find out what type of questions will give you the information you need 2 write the questions for your questionnaire make sure that the questions are clear and simple each student in the group should have their own copy of the same questionnaire to help you here are some examples of question types open what is your opinion of this website closed do you own a smartphone yes no submit multiple choice ordering which of these do you use for studying please put these reasons in order of please tick any that apply select more than one response importance for you library books tv 1 most important 6 least important internet newspapers 3 when you have finished writing your questionnaires exchange them with other groups and answer the ones you receive 4 collect your questionnaires from everyone who has completed one and analyse the results 1 what are the main trends 2 what conclusions can you come to 5 write three or four sentences as a summary of your results in this unit you have learnt about communications technology modal verbs of probability could might may and will expressing different levels of certainty different uses of will as a modal verb or future form');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 47, '▶▶ using going to and the present continuous tense for future events
▶▶ writing questionnaires
Unit 4 47');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'using going to and the present continuous tense for future events writing questionnaires unit 4 47');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 48, '5
 UNIT
The world of work
 1 Discuss the questions below in pairs or small groups.
 These are the top ten ‘dream jobs’, according to a UK survey.
 sports trainer or coach    
 actor    journalist     working for a non-profit organisation   
 musician or singer    photographer    
 writer    
 artist    
 pilot    racing driver
1 What does the phrase ‘dream job’ mean?    2 What order do you think the jobs came in?
2 Read the magazine article. Then complete the tasks on page 69.
MODERN LIVING | DREAM JOBS
30 Pianist and singer, Amina Kureishi: ‘Almost
 anyone can become a musician, but the trick is
 to make a living from it. I mean, there are singers,
 there are good singers and there are successful
 singers, but they’re
 35 three different things.
 For most of us it’s a
 life of late nights, long
 hours practising and
 A survey of 3,000 workers in the UK has revealed travelling from place to
 the top ten dream jobs. Being ‘dream’ jobs, a 40 place, being paid just
certain amount of fantasy is involved, but what enough to put food on
 is the reality behind the dream? We asked some the table. The majority of
 5 professionals what doing these jobs was really professional musicians
 like. need other incomes,
 Airline pilot, James Hutchings: ‘They didn’t really 45 usually from teaching.’');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 unit the world of work 1 discuss the questions below in pairs or small groups these are the top ten dream jobs according to a uk survey sports trainer or coach actor journalist working for a non profit organisation musician or singer photographer writer artist pilot racing driver 1 what does the phrase dream job mean 2 what order do you think the jobs came in 2 read the magazine article then complete the tasks on page 69 modern living dream jobs 30 pianist and singer amina kureishi almost anyone can become a musician but the trick is to make a living from it i mean there are singers there are good singers and there are successful singers but they re 35 three different things for most of us it s a life of late nights long hours practising and a survey of 3 000 workers in the uk has revealed travelling from place to the top ten dream jobs being dream jobs a 40 place being paid just certain amount of fantasy is involved but what enough to put food on is the reality behind the dream we asked some the table the majority of 5 professionals what doing these jobs was really professional musicians like need other incomes airline pilot james hutchings they didn t really 45 usually from teaching');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 48, 'make this the first choice, did they? I’m not sure my Charity worker, Ben Harper: ‘I can understand
 job is what people were thinking of. They probably why this work comes so high in the list. It’s the
 10 wanted to be jet fighter pilots. The work isn’t as job satisfaction, isn’t it? A lot of people probably
 exciting as people think. You don’t see the world, just feel they’d rather do something to help others than
 the insides of airports. There isn’t much job security 50 work for a company making money for someone
either. There are lots of ways you could lose your else. But the thing is that for most charity workers,
 job. It suits me at the moment because I’m young and it’s just an office job. Even non-profit organisations
 15 single, but I wouldn’t want to be still doing it in ten have to be run like businesses these days. The
 years’ time.’ people at the top are paid well, but those lower
 TV and theatre 55 down are often volunteers.’
actor, Jane Nicholson:
 ‘There’s nothing I’d
 20 rather do. The feeling
you get is like nothing
 else, and it outweighs
 the many negatives,
 like the pressure, the
 25 stage fright and the
long periods without
 work. Unless you’re
 a big star, you never know where the next job is
 going to come from.’
48 Unit 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'make this the first choice did they i m not sure my charity worker ben harper i can understand job is what people were thinking of they probably why this work comes so high in the list it s the 10 wanted to be jet fighter pilots the work isn t as job satisfaction isn t it a lot of people probably exciting as people think you don t see the world just feel they d rather do something to help others than the insides of airports there isn t much job security 50 work for a company making money for someone either there are lots of ways you could lose your else but the thing is that for most charity workers job it suits me at the moment because i m young and it s just an office job even non profit organisations 15 single but i wouldn t want to be still doing it in ten have to be run like businesses these days the years time people at the top are paid well but those lower tv and theatre 55 down are often volunteers actor jane nicholson there s nothing i d 20 rather do the feeling you get is like nothing else and it outweighs the many negatives like the pressure the 25 stage fright and the long periods without work unless you re a big star you never know where the next job is going to come from 48 unit 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 49, 'Period 1 / Reading and comprehension
1 Choose the correct meaning for these words from the text. Circle A or B.
 1 revealed (line 1) A repeated
 B shown
 2 fantasy (line 3) A unreality
 B excellence
 3 job security (line 12) A having a job that isn’t dangerous
 B being sure that you won’t lose your job
 4 outweighs (line 22) A is heavier than
 B is more important than
 5 stage fright (line 25) A feeling nervous before appearing in public
 B gradually becoming more afraid
 6 make a living (line 32) A feel more alive than before
 B earn enough money to survive
 7 charity (line 51) A non-profit organisation
 B taking great care
2 Decide whether the statements are TRUE or FALSE. Write the phrase or sentence from the text that
 helped you decide.
 1 James is surprised that so many people want to be pilots.
 TRUE   FALSE
2 Jane feels that her job is special.
 TRUE   FALSE
3 If you are a good enough singer, you will probably succeed in the end.
 TRUE   FALSE
4 Many musicians are also full-time teachers.
 TRUE   FALSE
5 Some people who work for charities are not paid.
 TRUE   FALSE
3 Discuss the questions in pairs or small groups.
 1 Which of the ten jobs would you prefer to have? Why?
 2 If your own dream job is not included in the list, what is it?
 3 How do you think the list of dream jobs would be different if you asked people in Palestine
 the same question?
Unit 5 49');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 1 choose the correct meaning for these words from the text circle a or b 1 revealed line 1 a repeated b shown 2 fantasy line 3 a unreality b excellence 3 job security line 12 a having a job that isn t dangerous b being sure that you won t lose your job 4 outweighs line 22 a is heavier than b is more important than 5 stage fright line 25 a feeling nervous before appearing in public b gradually becoming more afraid 6 make a living line 32 a feel more alive than before b earn enough money to survive 7 charity line 51 a non profit organisation b taking great care 2 decide whether the statements are true or false write the phrase or sentence from the text that helped you decide 1 james is surprised that so many people want to be pilots true false 2 jane feels that her job is special true false 3 if you are a good enough singer you will probably succeed in the end true false 4 many musicians are also full time teachers true false 5 some people who work for charities are not paid true false 3 discuss the questions in pairs or small groups 1 which of the ten jobs would you prefer to have why 2 if your own dream job is not included in the list what is it 3 how do you think the list of dream jobs would be different if you asked people in palestine the same question unit 5 49');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 50, 'Period 2 / Reading and comprehension
1 Discuss the questions in pairs or small groups.
 1 How important is it for schools to prepare students for working life?
 2 How early in their school years should students begin thinking about their future career?
 3 At what age do students begin choosing subjects in Palestine?
 4 When choosing your subjects for future study, which is more important: subjects you are interested in
 or those that could be useful in getting a job in the future?
2 Read the two texts quickly. Then complete these sentences.
 1 Text is probably a news story.
 2 Text is probably a newspaper or magazine article.
 3 Both texts are about the connection between and .
TEXT A EDUCATION TODAY');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 discuss the questions in pairs or small groups 1 how important is it for schools to prepare students for working life 2 how early in their school years should students begin thinking about their future career 3 at what age do students begin choosing subjects in palestine 4 when choosing your subjects for future study which is more important subjects you are interested in or those that could be useful in getting a job in the future 2 read the two texts quickly then complete these sentences 1 text is probably a news story 2 text is probably a newspaper or magazine article 3 both texts are about the connection between and text a education today');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 50, 'CASE STUDY: MILTON SECONDARY SCHOOL
 ary School
 1 Most schools claim to prepare students for the world of work, but Milton Second
 future pupils get an informal
 takes the claim very seriously. Before they even join the school,
 for the future.
 interview at their primary school to discuss their hopes and preferences
 and then in the
 2 The emphasis on employment continues during the first two years at Milton,
 years later, this
 third year all pupils spend a day doing work experience at a local company. Two
 s themselves.
 becomes a whole week spent with a company, usually arranged by the student
 which costs
 3 Throughout their secondary education, students have professional careers advice,
 it, though:
 the school over £30,000 a year. Head teacher Harriet Downs believes it’s worth
 bring in profess ional help. It’s part
 ‘Teachers aren’t trained as careers advisers,’ she says, ‘so we
 ment options
 of a co-ordinated programme that aims to make students aware of the employ
 work in their
 available, and how to make the most of them. It’s too late to start talking about
 final year.’
THE DAILY NEWS Wednesday 27 Feb 20—
 TEXT B');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'case study milton secondary school ary school 1 most schools claim to prepare students for the world of work but milton second future pupils get an informal takes the claim very seriously before they even join the school for the future interview at their primary school to discuss their hopes and preferences and then in the 2 the emphasis on employment continues during the first two years at milton years later this third year all pupils spend a day doing work experience at a local company two s themselves becomes a whole week spent with a company usually arranged by the student which costs 3 throughout their secondary education students have professional careers advice it though the school over 30 000 a year head teacher harriet downs believes it s worth bring in profess ional help it s part teachers aren t trained as careers advisers she says so we ment options of a co ordinated programme that aims to make students aware of the employ work in their available and how to make the most of them it s too late to start talking about final year the daily news wednesday 27 feb 20 text b');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 50, 'The Education Minister still true: ‘Nowadays, we know differently,
 talks job prospects don’t we? The best subjects for keeping
 your options open are ones like science,
 1 In a speech yesterday, the Education technology and engineering.’
 Minister advised students to avoid arts 2 It quickly became clear that the Minister’s
 subjects and choose science or maths if they words were controversial, with teachers
 want to improve their job prospects. In the and university heads reacting strongly
 past, he said, arts subjects like languages to his advice. ‘Of course science and
 and history were chosen by students who technology are important,’ said one, ‘but it
 didn’t have a clear idea of what they wanted would be completely wrong to neglect the
 to do in the future. He explained that this arts. They provide important skills and an
 was because of a feeling that they involved understanding of the world and people in
 skills that were useful for many different general. Also, the economy depends as much
 jobs, but he questioned whether this was on creativity as on technical knowledge.’
50 Unit 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'the education minister still true nowadays we know differently talks job prospects don t we the best subjects for keeping your options open are ones like science 1 in a speech yesterday the education technology and engineering minister advised students to avoid arts 2 it quickly became clear that the minister s subjects and choose science or maths if they words were controversial with teachers want to improve their job prospects in the and university heads reacting strongly past he said arts subjects like languages to his advice of course science and and history were chosen by students who technology are important said one but it didn t have a clear idea of what they wanted would be completely wrong to neglect the to do in the future he explained that this arts they provide important skills and an was because of a feeling that they involved understanding of the world and people in skills that were useful for many different general also the economy depends as much jobs but he questioned whether this was on creativity as on technical knowledge 50 unit 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 51, 'Period 2 / Reading and comprehension
3 Find words in the text that have these meanings.
 1 having or getting a job (Text A, paragraph 2)
 2 from beginning to end of (Text A, paragraph 3)
 3 giving good value (Text A, paragraph 3)
 4 different parts working together (Text A, paragraph 3)
 5 possibilities for the future (Text B, paragraph 1)
 6 causing a lot of argument (Text B, paragraph 2)
 7 ignore, not pay attention to (Text B, paragraph 2)
4 Use the words in Activity 3 to complete the sentences below.
 1 It’s good to have an interesting hobby, but don’t your studies.
 2 Learning is something that should continue your life.
 3 He has lots of different ideas about what to do, but no plan.
 4 A lot of students and teachers disagreed with the school’s decision to have a longer
 working day.
 5 It’s not spending money on a new computer if the old one still works.
 6 The Minister said the for future economic recovery were good.
 7 Graduates are more likely than non-graduates to find in the future.
5 Look at the phrases made with security
 application satisfaction
 the word job and use them to
 replace the underlined parts of job
 the sentences.
 prospects description opportunities
1 Your possibility of getting a job in future will be better if you choose technical subjects.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 3 find words in the text that have these meanings 1 having or getting a job text a paragraph 2 2 from beginning to end of text a paragraph 3 3 giving good value text a paragraph 3 4 different parts working together text a paragraph 3 5 possibilities for the future text b paragraph 1 6 causing a lot of argument text b paragraph 2 7 ignore not pay attention to text b paragraph 2 4 use the words in activity 3 to complete the sentences below 1 it s good to have an interesting hobby but don t your studies 2 learning is something that should continue your life 3 he has lots of different ideas about what to do but no plan 4 a lot of students and teachers disagreed with the school s decision to have a longer working day 5 it s not spending money on a new computer if the old one still works 6 the minister said the for future economic recovery were good 7 graduates are more likely than non graduates to find in the future 5 look at the phrases made with security application satisfaction the word job and use them to replace the underlined parts of job the sentences prospects description opportunities 1 your possibility of getting a job in future will be better if you choose technical subjects');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 51, '2 The problem is that I have no guarantee that my work will continue.
 3 He refused to do it because it wasn’t part of his list of duties involved in his job.  
 4 It’s important to know how to write a good letter or form to try and get a job.
 5 For her, feeling happy about what she does is more important than a high salary.  
 6 Because of economic problems, there aren’t as many chances to get work.
6 Read the texts again. Then answer the questions.
 1 What are future students encouraged to do before they begin studying at Milton School?
 2 Why aren’t teachers at Milton School expected to advise students about work?
 3 Why did students in the past without a clear idea of their future career tend to choose arts subjects?
 4 Why does the university head believe that arts and technical subjects are equally important?
Unit 5 51');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 the problem is that i have no guarantee that my work will continue 3 he refused to do it because it wasn t part of his list of duties involved in his job 4 it s important to know how to write a good letter or form to try and get a job 5 for her feeling happy about what she does is more important than a high salary 6 because of economic problems there aren t as many chances to get work 6 read the texts again then answer the questions 1 what are future students encouraged to do before they begin studying at milton school 2 why aren t teachers at milton school expected to advise students about work 3 why did students in the past without a clear idea of their future career tend to choose arts subjects 4 why does the university head believe that arts and technical subjects are equally important unit 5 51');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 52, 'Period 3 / Language and vocabulary study
1 Look at the examples of direct questions and reported or indirect questions.
 Then circle the correct words to complete the grammar rules.
Examples
 Direct questions
 ‘What is your job really like?’ ‘Have you enjoyed working for a charity?’
 ‘What subjects are you studying?’ ‘Is this still true?’
Complete the grammar rules
 1 In these direct questions, the subject comes before / after the verb.
 2 The questions on the left ask for information / a yes or no answer.
 3 The questions on the right ask for information / a yes or no answer.
Examples
 Reported / Indirect questions
 We asked a professional what his job was really like.
 I asked him what subjects he was studying.
 They asked him if / whether he had enjoyed working for a charity.
 He questioned if / whether this was still true.
Complete the grammar rules
 1 When reporting questions, the subject comes before / after the verb, as in
 normal sentences.
 2 Changes like moving tenses into the past and changing pronouns are the same
 as / different from normal reported speech.
 3 When reporting Wh- questions / Yes/No questions, we use either if or whether
 4 We use / don’t use question marks with reported questions.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples of direct questions and reported or indirect questions then circle the correct words to complete the grammar rules examples direct questions what is your job really like have you enjoyed working for a charity what subjects are you studying is this still true complete the grammar rules 1 in these direct questions the subject comes before after the verb 2 the questions on the left ask for information a yes or no answer 3 the questions on the right ask for information a yes or no answer examples reported indirect questions we asked a professional what his job was really like i asked him what subjects he was studying they asked him if whether he had enjoyed working for a charity he questioned if whether this was still true complete the grammar rules 1 when reporting questions the subject comes before after the verb as in normal sentences 2 changes like moving tenses into the past and changing pronouns are the same as different from normal reported speech 3 when reporting wh questions yes no questions we use either if or whether 4 we use don t use question marks with reported questions');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 52, '2 Report the questions.
 1 ‘Where is the nearest police station?’
 He asked .
 2 ‘Was that the best way to do the job?’
 I asked her .
 3 ‘How did you manage to do the work so quickly?’
 They asked him .
 4 ‘Who do you want to speak to?’
 She asked me .
 5 ‘Can you speak any foreign languages?’
 He asked her .
 6 ‘Do Palestinian students usually choose technical subjects?’
 I asked .
52 Unit 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 report the questions 1 where is the nearest police station he asked 2 was that the best way to do the job i asked her 3 how did you manage to do the work so quickly they asked him 4 who do you want to speak to she asked me 5 can you speak any foreign languages he asked her 6 do palestinian students usually choose technical subjects i asked 52 unit 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 53, 'Period 3 / Language and vocabulary study
3 Look at the examples. Then complete the grammar rules by adding subject or object.
Examples
 Jamal phoned Ahmed.
 ‘Who phoned Ahmed?’ ‘Jamal.’
 ‘Who did Jamal phone?’ ‘Ahmed.’
 The storm destroyed houses.
 ‘What destroyed the houses?’ ‘The storm.’
 ‘What did the storm destroy?’ ‘Houses.’
Complete the grammar rules
 1 When who or what refers to the of the question, we use
 the normal sentence order (subject + verb).
 2 When who or what refers to the of the question, we use
 the question order (do/did + subject + infinitive verb).
4 Read the situation. Then write a question for each answer.
 The teacher asked Faisal a question, but the question confused him. That evening, he asked his father,
 who told him the answer.
1 Who ? The teacher.
 2 Who ? Faisal.
 3 What ? The question.
 4 Who ask? His father.
 5 Who Faisal’s father? Faisal.
 6 Who ? His father.
Period 4 / Language and vocabulary study
1 Compare the examples. Then answer the questions.
Examples
 A Is it a long way to walk?
 B Isn’t it a long way to walk? (I’m not sure I can manage that.)
 C Did you ask for his phone number?
 D Didn’t you ask for his phone number? (If not, how can we call him back?)
1 Which question suggests that the speaker has doubts?
 2 Which question suggests that the speaker is annoyed?
 3 What type of question (positive or negative) do we use to express feelings like anger and surprise?
Unit 5 53');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 3 look at the examples then complete the grammar rules by adding subject or object examples jamal phoned ahmed who phoned ahmed jamal who did jamal phone ahmed the storm destroyed houses what destroyed the houses the storm what did the storm destroy houses complete the grammar rules 1 when who or what refers to the of the question we use the normal sentence order subject verb 2 when who or what refers to the of the question we use the question order do did subject infinitive verb 4 read the situation then write a question for each answer the teacher asked faisal a question but the question confused him that evening he asked his father who told him the answer 1 who the teacher 2 who faisal 3 what the question 4 who ask his father 5 who faisal s father faisal 6 who his father period 4 language and vocabulary study 1 compare the examples then answer the questions examples a is it a long way to walk b isn t it a long way to walk i m not sure i can manage that c did you ask for his phone number d didn t you ask for his phone number if not how can we call him back 1 which question suggests that the speaker has doubts 2 which question suggests that the speaker is annoyed 3 what type of question positive or negative do we use to express feelings like anger and surprise unit 5 53');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 54, 'Period 4 / Language and vocabulary study
2 Match the negative questions with their suggested meanings.
 NEGATIVE QUESTIONS SUGGESTED MEANINGS
 1 Don’t you know the answer? a You’ve been doing it for two hours.
 2 Didn’t you enjoy the film? b I think I recognise your face.
 3 Haven’t you finished yet? c I thought you were good at maths.
 4 Won’t that cause problems? d It’s starting to annoy me.
 5 Weren’t you at the same school as me? e I really liked it.
 6 Can’t you play it a bit quieter? f It may not be as simple as you think.
3 Look at the examples of question tags. Then complete the rules.
Examples
 It’s the job satisfaction, isn’t it? I shouldn’t really do this, should I?
 You’ve made a mistake, haven’t you? Nowadays, we know differently, don’t
 we?
Complete the grammar rules
 1 When the main sentence is positive, the tag is usually ;
 when the main sentence is negative, the tag is usually .
 2 When the main verb is be, an auxiliary verb (e.g. ) or a
 verb (e.g. should), we repeat this in the tag.
 3 With all other verbs, we use the auxiliary verb in the tag.
4 Add question tags to the sentences.
 1 You aren’t sure about it, ? 2 It can’t be as easy as it looks, ?
 3 You won’t forget the number, ? 4 He’s never usually late, ?
 5 She lived in your town, ? 6 She doesn’t know the answer, ?
 7 The letter hasn’t arrived yet, ? 8 You two went to the same university, ?
 9 We’re studying the same subjects, ? 10 They didn’t answer the question, ?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 2 match the negative questions with their suggested meanings negative questions suggested meanings 1 don t you know the answer a you ve been doing it for two hours 2 didn t you enjoy the film b i think i recognise your face 3 haven t you finished yet c i thought you were good at maths 4 won t that cause problems d it s starting to annoy me 5 weren t you at the same school as me e i really liked it 6 can t you play it a bit quieter f it may not be as simple as you think 3 look at the examples of question tags then complete the rules examples it s the job satisfaction isn t it i shouldn t really do this should i you ve made a mistake haven t you nowadays we know differently don t we complete the grammar rules 1 when the main sentence is positive the tag is usually when the main sentence is negative the tag is usually 2 when the main verb is be an auxiliary verb e g or a verb e g should we repeat this in the tag 3 with all other verbs we use the auxiliary verb in the tag 4 add question tags to the sentences 1 you aren t sure about it 2 it can t be as easy as it looks 3 you won t forget the number 4 he s never usually late 5 she lived in your town 6 she doesn t know the answer 7 the letter hasn t arrived yet 8 you two went to the same university 9 we re studying the same subjects 10 they didn t answer the question');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 54, '5 Look at the example. Then complete the sentences with a word and preposition from
 the boxes.
Nouns / verbs / adjectives Prepositions
 protect expert aware satisfied in for from with between of
 choose suitable
1 The careers adviser can make students aware of job opportunities.
 2 This job isn’t really older people.
 3 They have to wear special clothes to them injury.
 4 You may have to job satisfaction and a high salary.
 5 He isn’t his present job so he wants to apply for another.
 6 The school brought in an careers advice.
54 Unit 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 look at the example then complete the sentences with a word and preposition from the boxes nouns verbs adjectives prepositions protect expert aware satisfied in for from with between of choose suitable 1 the careers adviser can make students aware of job opportunities 2 this job isn t really older people 3 they have to wear special clothes to them injury 4 you may have to job satisfaction and a high salary 5 he isn t his present job so he wants to apply for another 6 the school brought in an careers advice 54 unit 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 55, 'Period 5 / Integrated skills
1 Discuss the questions in pairs or small groups.
 1 Students at the school you read about in Period 2 usually arrange their own work experience.
 Why do you think the school doesn’t do it for them?
 2 What do you think the students gain from the experience?
 3 Is this something that you would find useful? Why? / Why not?
2 Listen and complete the notes with words from the conversation.
Arranging work experience week
• Find (1) companies (on Internet, or school can provide a
 (2) ).
 • Write letter explaining who you are, etc.
 • Give clear information about the (3 ) you need to go there.
 • Tell them your (4) school subjects (or next year’s).
 • Don’t be too particular about kind of work (this gives more (5) ).
 • Include (6) details.
 • Show letter to teacher to (7) , then save and (8)
 the number of copies needed.
3 Look at the student’s letter and show the purposes of the sentences by putting the correct
 letter in each box.
 A Introduce yourself B Say that you might accept any kind of work
 C Explain why you are writing D Give the dates you are interested in
 E Offer to provide more details if necessary F Say what you are studying');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 discuss the questions in pairs or small groups 1 students at the school you read about in period 2 usually arrange their own work experience why do you think the school doesn t do it for them 2 what do you think the students gain from the experience 3 is this something that you would find useful why why not 2 listen and complete the notes with words from the conversation arranging work experience week find 1 companies on internet or school can provide a 2 write letter explaining who you are etc give clear information about the 3 you need to go there tell them your 4 school subjects or next year s don t be too particular about kind of work this gives more 5 include 6 details show letter to teacher to 7 then save and 8 the number of copies needed 3 look at the student s letter and show the purposes of the sentences by putting the correct letter in each box a introduce yourself b say that you might accept any kind of work c explain why you are writing d give the dates you are interested in e offer to provide more details if necessary f say what you are studying');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 55, 'Dear Sir / Madam,
 your company.
 I am writing to ask if it would be possible for me to do work experience with
 arrange a week of
 I am a 16-year-old student at Milton Secondary School and I am trying to
 work experience at a local company for the week beginning Monday April 20th.
 gy, so it would
 My main subjects next year will be geography, biology and information technolo
 these subjects.
 be perfect if I could spend a week doing something connected with one of
 However, I would be grateful for any experience you are able to offer.
 or by email.
 If you need any further information, please contact me at the above address
 I look forward to hearing from you.
 Yours faithfully,
Unit 5 55');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'dear sir madam your company i am writing to ask if it would be possible for me to do work experience with arrange a week of i am a 16 year old student at milton secondary school and i am trying to work experience at a local company for the week beginning monday april 20th gy so it would my main subjects next year will be geography biology and information technolo these subjects be perfect if i could spend a week doing something connected with one of however i would be grateful for any experience you are able to offer or by email if you need any further information please contact me at the above address i look forward to hearing from you yours faithfully unit 5 55');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 56, 'Period 6 / Writing
1 Read the extract from a job-finding website and answer the question.
jobfinder.com
Upload your CV |  RESOURCES | JOBS |  LOGIN
 JOB FINDER SEARCH
Experts have calculated that a very large majority of job
 opportunities are part of a ‘hidden’ or ‘closed’ job market. Upload
 Only about 15–20% of jobs are publicly advertised (and your CV
 some claim that even this figure is too high).
LATEST JOBS
 Business Development
 Manager
 Palestine
Store Manager
 Nablus
Business Development
 Manager
 Jenin
Which two of the sentences below are a logical conclusion from the text?
 A You might have some success by sending general enquiry letters to companies. It certainly won’t do
 any harm.
 B The best way to solve this problem is to look more carefully in different places: not just newspapers,
 but also magazines and the Internet.
 C What you need to do is expand your circle of contacts. Send emails to people you know and use social
 media websites, especially those specially designed for professional users.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 1 read the extract from a job finding website and answer the question jobfinder com upload your cv resources jobs login job finder search experts have calculated that a very large majority of job opportunities are part of a hidden or closed job market upload only about 15 20 of jobs are publicly advertised and your cv some claim that even this figure is too high latest jobs business development manager palestine store manager nablus business development manager jenin which two of the sentences below are a logical conclusion from the text a you might have some success by sending general enquiry letters to companies it certainly won t do any harm b the best way to solve this problem is to look more carefully in different places not just newspapers but also magazines and the internet c what you need to do is expand your circle of contacts send emails to people you know and use social media websites especially those specially designed for professional users');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 56, '2 Read the sentences. Then divide them into two groups: a personal email and a formal
 enquiry letter.
 I’m leaving school at the end of June and I need to find some work.
 Could you ask around and see if there’s anything suitable?
 I have good language and IT skills, which I hope would make me suitable for various jobs.
 Basically, though, I don’t mind what I do.
 I am writing to enquire about possible vacancies with your company.
 Thanks a lot.
 I’ve attached my CV in case that would be useful.
 If you need any further information, please contact me.
 I am currently looking for employment as I am due to leave school at the end of June.
 This is just a quick message to ask if you could do me a favour.
 I enclose my CV and would be grateful if you could keep it on file in case of any future opportunities.
 Thank you very much for your help.
 I was just wondering if there were any vacancies at your place.
 I’m good at languages and IT, so anything using those skills would be great.
56 Unit 5');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 read the sentences then divide them into two groups a personal email and a formal enquiry letter i m leaving school at the end of june and i need to find some work could you ask around and see if there s anything suitable i have good language and it skills which i hope would make me suitable for various jobs basically though i don t mind what i do i am writing to enquire about possible vacancies with your company thanks a lot i ve attached my cv in case that would be useful if you need any further information please contact me i am currently looking for employment as i am due to leave school at the end of june this is just a quick message to ask if you could do me a favour i enclose my cv and would be grateful if you could keep it on file in case of any future opportunities thank you very much for your help i was just wondering if there were any vacancies at your place i m good at languages and it so anything using those skills would be great 56 unit 5');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 57, 'Period 6 / Writing
3 Now write the sentences for each group in the right order.
SEND
From: jmurray342@firstnet.com
 To: Chris.harrison@hotmail.co.uk
Subject: a favour
Hello Chris
Best wishes,
Jim
Dear Sir / Madam
Yours faithfully,
J Murray
 Mr James Murray
4 Write a general enquiry letter to a local company with your own information, using the
 letters in this Period and Period 5 as models.
In this Unit you have learnt about:
 ▶▶ jobs and work
▶▶ phrases made with job + noun
▶▶ reported questions
▶▶ subject / object questions
▶▶ negative questions
▶▶ question tags (form and meaning / pronunciation)
▶▶ writing general enquiry letters
Unit 5 57');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 3 now write the sentences for each group in the right order send from jmurray342 firstnet com to chris harrison hotmail co uk subject a favour hello chris best wishes jim dear sir madam yours faithfully j murray mr james murray 4 write a general enquiry letter to a local company with your own information using the letters in this period and period 5 as models in this unit you have learnt about jobs and work phrases made with job noun reported questions subject object questions negative questions question tags form and meaning pronunciation writing general enquiry letters unit 5 57');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 58, '6
 UNIT
In business
 1 Discuss the questions in pairs or small groups.
 1 What problems might you face when starting a new business?
 2 Are there any particular problems a new business might have in Palestine?
 3 In Palestine, why might an Internet-based company be easier to start than, for example, a company
 that makes things?
2 Read the article. Then complete the tasks on page 79.
BUSINESS START-UPS
 GRAPHIC DESIGN
 Information and Communications Technology businesses could be the
 best hope for the economic future of Palestine, according to experts
 inside and outside the country. A recent report said that the ICT sector
 makes up over 5% of the Palestinian economy.
 5 Why ICT? For Mustafa Jawad, the 23-year-old head of an online graphic
 design company, the answer is simple: ‘For an ICT start-up, all you need
 is a computer and a connection. You can distribute your final product by
 exporting it to the Internet cloud.’ There are still problems, though. The main
 one is a lack of 3G networks in Palestine, because access to the necessary
 10 wavebands is not available yet.
Mustafa was always good at art and languages, and when he finished school
 everyone advised him to study English at university. Instead, he taught himself
 how to programme and started making his own software programmes. His
 first attempt was a game, which was so popular with his fellow students that
 15 he decided starting his own company might be a real possibility.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '6 unit in business 1 discuss the questions in pairs or small groups 1 what problems might you face when starting a new business 2 are there any particular problems a new business might have in palestine 3 in palestine why might an internet based company be easier to start than for example a company that makes things 2 read the article then complete the tasks on page 79 business start ups graphic design information and communications technology businesses could be the best hope for the economic future of palestine according to experts inside and outside the country a recent report said that the ict sector makes up over 5 of the palestinian economy 5 why ict for mustafa jawad the 23 year old head of an online graphic design company the answer is simple for an ict start up all you need is a computer and a connection you can distribute your final product by exporting it to the internet cloud there are still problems though the main one is a lack of 3g networks in palestine because access to the necessary 10 wavebands is not available yet mustafa was always good at art and languages and when he finished school everyone advised him to study english at university instead he taught himself how to programme and started making his own software programmes his first attempt was a game which was so popular with his fellow students that 15 he decided starting his own company might be a real possibility');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 58, 'His big breakthrough came when he attended a ‘start-up weekend’ in
 Ramallah. He managed to get a small amount of financial support, which
 gave him the time to develop more ideas. Perhaps more importantly, he met
 other business people, both Palestinian and from other countries. He learnt
 20 a lot about the practical side of running a business and about how to get his
products noticed.
Mustafa is currently working on a programme that makes the teaching of
 chemistry in schools more fun. He has already had interest from within
 Palestine and from other countries in the Arab world. Like a lot of other
 25 young Palestinian business people, he wants to do something positive to help
his country, but he stresses that his company isn’t a humanitarian operation.
 ‘It’s a business,’ he says, ‘and the aim is to get good returns on the investment.’
One way he believes he can help is to pass on what he’s learnt to others even
 younger than he is. ‘I learnt a lot from that start-up weekend. When I go to
 30 the next one, I hope I’ll learn more, but I’ll also be able to advise others.’
58 Unit 6');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'his big breakthrough came when he attended a start up weekend in ramallah he managed to get a small amount of financial support which gave him the time to develop more ideas perhaps more importantly he met other business people both palestinian and from other countries he learnt 20 a lot about the practical side of running a business and about how to get his products noticed mustafa is currently working on a programme that makes the teaching of chemistry in schools more fun he has already had interest from within palestine and from other countries in the arab world like a lot of other 25 young palestinian business people he wants to do something positive to help his country but he stresses that his company isn t a humanitarian operation it s a business he says and the aim is to get good returns on the investment one way he believes he can help is to pass on what he s learnt to others even younger than he is i learnt a lot from that start up weekend when i go to 30 the next one i hope i ll learn more but i ll also be able to advise others 58 unit 6');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 59, 'Period 1 / Reading and comprehension
1 Find words highlighted in the text that have these meanings.
 1 send to other places 6 event that made a big difference
 2 try 7 profits
 3 relating to pictures 8 not having (enough)
 4 part of a country’s economy 9 concerned with helping people
 5 at the moment 10 managing
2 Use the words in Part 1 to complete the sentences below.
 1 After months of trying to find a solution, they finally made a .
 2 A good transport system is needed to products around the country.
 3 He made a lot of mistakes because of his of experience.
 4 Several organisations have sent medical supplies to the area.
 5 The country’s financial has done better than other areas of the economy.
 6 explanations are easier to understand than written words.
 7 ICT start-ups are growing faster than any other kind of company.
 8 The on this kind of investment are quite low at the moment.
 9 Don’t forget that your own company is hard work.
 10 It was a good , but it didn’t quite succeed.
3 Answer the questions.
 1 Who says that ICT companies are important for the future of Palestine?
2 What is the biggest problem for ICT companies in Palestine?
3 How did Mustafa learn to make computer software?
4 What did Mustafa find most useful about the start-up weekend in Ramallah?
5 What are Mustafa’s two aims in business?
 and
 6 What does Mustafa hope to do at the next start-up weekend?
 and
3 Work In pairs or small groups. Put the steps in starting a business into the correct order.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 1 find words highlighted in the text that have these meanings 1 send to other places 6 event that made a big difference 2 try 7 profits 3 relating to pictures 8 not having enough 4 part of a country s economy 9 concerned with helping people 5 at the moment 10 managing 2 use the words in part 1 to complete the sentences below 1 after months of trying to find a solution they finally made a 2 a good transport system is needed to products around the country 3 he made a lot of mistakes because of his of experience 4 several organisations have sent medical supplies to the area 5 the country s financial has done better than other areas of the economy 6 explanations are easier to understand than written words 7 ict start ups are growing faster than any other kind of company 8 the on this kind of investment are quite low at the moment 9 don t forget that your own company is hard work 10 it was a good but it didn t quite succeed 3 answer the questions 1 who says that ict companies are important for the future of palestine 2 what is the biggest problem for ict companies in palestine 3 how did mustafa learn to make computer software 4 what did mustafa find most useful about the start up weekend in ramallah 5 what are mustafa s two aims in business and 6 what does mustafa hope to do at the next start up weekend and 3 work in pairs or small groups put the steps in starting a business into the correct order');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 59, 'SEVEN STEPS TO STARTING YOUR OWN BUSINESS
 Market the product 1
 Take advice 2
 Look to the future 3
 Get financial support 4
 Do your research 5
 Have an idea 6
 Develop your product 7
Unit 6 59');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'seven steps to starting your own business market the product 1 take advice 2 look to the future 3 get financial support 4 do your research 5 have an idea 6 develop your product 7 unit 6 59');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 60, 'Period 2 / Reading and comprehension
1 Add the explanations below to the table under the right heading.
 ▸ You can’t stand still in business. You have to keep thinking ahead to what comes next.
 ▸ There’s no point in having a great product if nobody knows about it.
 ▸ Think of something people would find really helpful and would pay money for.
 ▸ There’s lots of help out there, from friends and family or on the Internet, so use it.
 ▸ Would people really welcome what you’re offering? Are there possible competitors providing something
 similar? If so, how is your idea different?
 ▸ You’ll probably need some money to get started, but make sure you don’t end up owing too much or
 losing control of your company.
 ▸ Make the idea a reality. If it’s a physical product, you’ll need to find a way to have it made for you.
SEVEN STEPS TO STARTING YOUR OWN BUSINESS
1 Have an idea
2 Take advice
3 Do your research
4 Develop your product
5 Get financial support
6 Market the product
7 Look to the future
2 Read the article. Then complete the tasks on page 81.
MODERN LIVING | YOUNG BUSINESS PEOPLE
We asked three young business people about their experience of
 starting up in business. Here is what they said.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 add the explanations below to the table under the right heading you can t stand still in business you have to keep thinking ahead to what comes next there s no point in having a great product if nobody knows about it think of something people would find really helpful and would pay money for there s lots of help out there from friends and family or on the internet so use it would people really welcome what you re offering are there possible competitors providing something similar if so how is your idea different you ll probably need some money to get started but make sure you don t end up owing too much or losing control of your company make the idea a reality if it s a physical product you ll need to find a way to have it made for you seven steps to starting your own business 1 have an idea 2 take advice 3 do your research 4 develop your product 5 get financial support 6 market the product 7 look to the future 2 read the article then complete the tasks on page 81 modern living young business people we asked three young business people about their experience of starting up in business here is what they said');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 60, 'Three years ago, when he was just fourteen, Pete Finn developed an app that
 was so popular that he sold it to a major IT company, giving him the money to
 spend on developing new ideas. His advice:
 ‘I never had any training. I just jumped straight into things. After all, you don’t
 want to spend a long time getting everything perfect and then find the market
 has disappeared. But my lack of experience meant that I made some expensive
 mistakes at first. In the end, someone warned me against putting all my profits into
 developing new ideas instead of keeping some back to pay tax. But before that I’d
 had some unpleasant moments.’
60 Unit 6');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'three years ago when he was just fourteen pete finn developed an app that was so popular that he sold it to a major it company giving him the money to spend on developing new ideas his advice i never had any training i just jumped straight into things after all you don t want to spend a long time getting everything perfect and then find the market has disappeared but my lack of experience meant that i made some expensive mistakes at first in the end someone warned me against putting all my profits into developing new ideas instead of keeping some back to pay tax but before that i d had some unpleasant moments 60 unit 6');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 61, 'Period 2 / Reading and comprehension
Seventeen-year-old Anita Simons started out Hashem Ali is the nineteen-year-old owner
 making jewellery for friends and now sells it to of a company that makes online music videos.
 top fashion shops and direct to the public via His top tips:
 her online company. She says:
 ‘I think initially the key thing is to understand the
 ‘One of the most important things I’ve had to market. Work out who your potential customers
 learn to do is decide the most effective way are, who your competitors are, what they offer
 of spending money. You need to work out the and how you could do it better. It’s easy these
 financial figures and have them checked by days to get professional help with this kind of
 someone who understands money. Luckily my market research. After that, just be determined
 parents are both in business themselves, so 35 and don’t give up if things get difficult (which
they advised me to spend more on marketing, they almost certainly will at some point).
 less on product development, or whatever. Starting and running a business is hard work.
 Wherever it comes from, getting good advice is If you think it’s only going to be a nine-to-five
 very important.’ job, you should go and do something else.’
1 Answer the questions. Which person …
 1 had help from family members? 4 advises people not to wait too long?
 2 warns that success doesn’t come easily? 5 talks about spending priorities?
 3 learnt from his/her mistakes?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension seventeen year old anita simons started out hashem ali is the nineteen year old owner making jewellery for friends and now sells it to of a company that makes online music videos top fashion shops and direct to the public via his top tips her online company she says i think initially the key thing is to understand the one of the most important things i ve had to market work out who your potential customers learn to do is decide the most effective way are who your competitors are what they offer of spending money you need to work out the and how you could do it better it s easy these financial figures and have them checked by days to get professional help with this kind of someone who understands money luckily my market research after that just be determined parents are both in business themselves so 35 and don t give up if things get difficult which they advised me to spend more on marketing they almost certainly will at some point less on product development or whatever starting and running a business is hard work wherever it comes from getting good advice is if you think it s only going to be a nine to five very important job you should go and do something else 1 answer the questions which person 1 had help from family members 4 advises people not to wait too long 2 warns that success doesn t come easily 5 talks about spending priorities 3 learnt from his her mistakes');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 61, '2 What advice do all three people give? (It is one of the seven steps in the table.)
3 Look at the different uses
 market research marketing market value
 of the word market and
 complete the definitions. MARKET
 financial markets upmarket market share
1 You need to do to find out if people will buy your product.
 2 is a way of letting people know about your product.
 3 People buy and sell national currencies on the .
 4 Your tells you how much of the market you have compared with
 your competitors.
 5 The of a product is how much you can sell it for.
 6 A product described as is a more expensive luxury item.
3 Discuss the questions in pairs or small groups.
 1 What qualifications and personal qualities do you think are needed to be a successful business person?
 2 Do you think you have the right character and attitudes to succeed in business?
Anyone can do it if they have a
 good idea, get good advice and
 have enough determination. I’ve got ideas, but I don’t know
 enough about financial matters.
Unit 6 61');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 what advice do all three people give it is one of the seven steps in the table 3 look at the different uses market research marketing market value of the word market and complete the definitions market financial markets upmarket market share 1 you need to do to find out if people will buy your product 2 is a way of letting people know about your product 3 people buy and sell national currencies on the 4 your tells you how much of the market you have compared with your competitors 5 the of a product is how much you can sell it for 6 a product described as is a more expensive luxury item 3 discuss the questions in pairs or small groups 1 what qualifications and personal qualities do you think are needed to be a successful business person 2 do you think you have the right character and attitudes to succeed in business anyone can do it if they have a good idea get good advice and have enough determination i ve got ideas but i don t know enough about financial matters unit 6 61');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 62, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then complete the grammar rules.
Examples
 ‘We think you should spend more on marketing.’ They told / advised me to spend more on marketing.
 ‘You shouldn’t spend all your money.’ A lot of people told / advised / warned him not to
 spend all his money.
 ‘Don’t forget that business start-ups are really hard work.’ A friend told / advised / warned me that business
 start-ups were really hard work.
 ‘Don’t put all your profits into developing new ideas.’ Someone advised / warned me against putting all
 my profits into developing new ideas.
Complete the grammar rules
 1 We use the verbs to report orders / instructions, and to report
 negative advice.
 2 Tell, advise and warn are all followed by an object and the form of the verb.
 3 When we use the word not, we put it the object and the infinitive.
 4 After all three verbs, we can use that + a clause with a verb in a tense.
 5 After advise and warn, we can use against + the form of the verb.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then complete the grammar rules examples we think you should spend more on marketing they told advised me to spend more on marketing you shouldn t spend all your money a lot of people told advised warned him not to spend all his money don t forget that business start ups are really hard work a friend told advised warned me that business start ups were really hard work don t put all your profits into developing new ideas someone advised warned me against putting all my profits into developing new ideas complete the grammar rules 1 we use the verbs to report orders instructions and to report negative advice 2 tell advise and warn are all followed by an object and the form of the verb 3 when we use the word not we put it the object and the infinitive 4 after all three verbs we can use that a clause with a verb in a tense 5 after advise and warn we can use against the form of the verb');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 62, '2 Report the pieces of advice in two different ways.
 1 ‘You’d better not invest money in that company.’
 A financial expert told .
 A financial expert warned .
 2 ‘It would be better to spend more money on developing your new products.’
 My father advised .
 My father told .
 3 ‘Remember that the value of investments can go down as well as up.’
 The article warned that .
 The article told readers .
 4 ‘You should do a lot of market research before setting up a company.’
 Everyone advised .
 Everyone told me that .
 5 ‘Don’t spend money on things that you can’t really afford.’
 My friend warned .
 My friend advised .
 6 ‘It’s not a good idea to give up control just to get financial support.’
 His advisor warned .
 His advisor told him that .
62 Unit 6');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 report the pieces of advice in two different ways 1 you d better not invest money in that company a financial expert told a financial expert warned 2 it would be better to spend more money on developing your new products my father advised my father told 3 remember that the value of investments can go down as well as up the article warned that the article told readers 4 you should do a lot of market research before setting up a company everyone advised everyone told me that 5 don t spend money on things that you can t really afford my friend warned my friend advised 6 it s not a good idea to give up control just to get financial support his advisor warned his advisor told him that 62 unit 6');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 63, 'Period 3 / Language and vocabulary study
3 Look at the examples. Then answer the question.
Examples
 The prisoners broke through the fence and escaped.
 His big breakthrough came when he attended a ‘start-up weekend’.
What is the connection in meaning between the phrasal verb break through and the noun a breakthrough?
4 Match the phrasal verbs with their meanings. Then join them into one-word nouns and
 use them to complete the sentences below.
 PHRASAL VERBS MEANINGS
 1 take over a leave the ground
 2 cut back b stop working properly
 3 break down c be ready if needed
 4 take off d reduce spending
 5 hand over e get control
 6 stand by f give responsibility to someone else
1 We were spending too much so we’ve had to introduce some cutback s.
 2 The period between the old manager and the new one was a difficult time.
 3 There was a misunderstanding because of a in communications.
 4 Please fasten your seat belt during and landing.
 5 If this printer doesn’t work, there’s another one on .
 6 We need to stop this of our business by a larger company.
Period 4 / Language and vocabulary study
1 Look at the examples. Then complete the grammar rules.
Examples
 If it’s a physical product, you’ll need to find a way to have it made for you.
 Have the figures checked by someone who understands money.
 He learnt a lot about how to get his products noticed.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 3 look at the examples then answer the question examples the prisoners broke through the fence and escaped his big breakthrough came when he attended a start up weekend what is the connection in meaning between the phrasal verb break through and the noun a breakthrough 4 match the phrasal verbs with their meanings then join them into one word nouns and use them to complete the sentences below phrasal verbs meanings 1 take over a leave the ground 2 cut back b stop working properly 3 break down c be ready if needed 4 take off d reduce spending 5 hand over e get control 6 stand by f give responsibility to someone else 1 we were spending too much so we ve had to introduce some cutback s 2 the period between the old manager and the new one was a difficult time 3 there was a misunderstanding because of a in communications 4 please fasten your seat belt during and landing 5 if this printer doesn t work there s another one on 6 we need to stop this of our business by a larger company period 4 language and vocabulary study 1 look at the examples then complete the grammar rules examples if it s a physical product you ll need to find a way to have it made for you have the figures checked by someone who understands money he learnt a lot about how to get his products noticed');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 63, 'Complete the grammar rules
 1 We make the ‘causative’ structure to have / get something done
 with the verbs or , followed by an object and
 a past .
 2 We use the structure to talk about actions we don’t do ourselves,
 but ask / tell / pay someone else to do us.
Unit 6 63');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'complete the grammar rules 1 we make the causative structure to have get something done with the verbs or followed by an object and a past 2 we use the structure to talk about actions we don t do ourselves but ask tell pay someone else to do us unit 6 63');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 64, 'Period 4 / Language and vocabulary study
2 Make sentences using have / get + the object in brackets + the past participle of a verb in
 the box.
 sign service redecorate cut repair check
Example: You’d better (the car). The engine is starting to make some strange noises.
 You’d better have the car serviced. The engine is starting to make some strange noises.
 1 He needs to (his watch) because it’s stopped working.
2 They had to (the kitchen) because of water damage.
3 You should (your hair) before you go for the interview.
4 I must (these letters) by the manager before he leaves.
5 I’m going to (this application) before I send it in case there are any mistakes.
3 Look at the examples. Then match the phrases 1–4 with their meanings.
Examples
 She has been in business since she left school.
 He’s away all next week on business.
 Luckily, the bus was late leaving, so we were in time to catch it.
 You have to be on time. We can’t wait for you.
PREPOSITION + NOUN PHRASE MEANING
 1 in business a for business reasons
 2 on business b with enough time, not missing something
 3 in time c at the right time
 4 on time d working in the business field
4 Replace the underlined parts of the sentences with a phrase made from in or on + a word
 in the box.
 sale advance writing danger receipt debt
1 You can pay for the goods when you get them. You don’t need to pay before.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 2 make sentences using have get the object in brackets the past participle of a verb in the box sign service redecorate cut repair check example you d better the car the engine is starting to make some strange noises you d better have the car serviced the engine is starting to make some strange noises 1 he needs to his watch because it s stopped working 2 they had to the kitchen because of water damage 3 you should your hair before you go for the interview 4 i must these letters by the manager before he leaves 5 i m going to this application before i send it in case there are any mistakes 3 look at the examples then match the phrases 1 4 with their meanings examples she has been in business since she left school he s away all next week on business luckily the bus was late leaving so we were in time to catch it you have to be on time we can t wait for you preposition noun phrase meaning 1 in business a for business reasons 2 on business b with enough time not missing something 3 in time c at the right time 4 on time d working in the business field 4 replace the underlined parts of the sentences with a phrase made from in or on a word in the box sale advance writing danger receipt debt 1 you can pay for the goods when you get them you don t need to pay before');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 64, '2 Borrowing can be a problem. You don’t want to find yourself owing people money.
 3 The company is in the risky situation of having to close.
 4 The new product will be available to buy from next month.
 5 You have to apply for this job with a letter, not by phone or email.
64 Unit 6');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '2 borrowing can be a problem you don t want to find yourself owing people money 3 the company is in the risky situation of having to close 4 the new product will be available to buy from next month 5 you have to apply for this job with a letter not by phone or email 64 unit 6');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 65, 'Period 5 / Integrated skills
1 Look at the letters on page 132. Then answer the questions below.
 1 Who is Carlo Andretti?
 2 Who is Ralph Allen?
 3 What does Mr Andretti’s company want to buy?
 4 What is the main information they want?
 5 What else do they need to know?
2 Read the reply to Mr Andretti below. Then listen to the conversation between the
 Production Manager and Mr Allen, the General Manager, and complete the letter.
 Use information from the conversation and from the third letter on page 132.
Your ref: (1)
Re: possible order for (2)
Dear Mr Andretti
Thank you for your letter. Mr Allen has asked (3)
 reply to your questions.
 your
 I am pleased to tell you that we will be able to supply the switches within
 required deliver y period of (4) . We are able to
 offer a (5) on the normal unit price of
 (6) for orders of (7)
 or more. Could you please let us know how many you would need?
I can also confirm that our products have a (8)
 guarantee (full (9) of any parts that may develop
 a problem). Finally, payment can be made by (10)
 or, if you prefer, by (11) .
you.
 Thank you again for your interest, and I look forward to hearing from
Yours sincerely,
 F. Sutherland
 Ms Fay Sutherland
 Production Manager
 Bestelec Ltd
3 Listen again to check your answers.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 look at the letters on page 132 then answer the questions below 1 who is carlo andretti 2 who is ralph allen 3 what does mr andretti s company want to buy 4 what is the main information they want 5 what else do they need to know 2 read the reply to mr andretti below then listen to the conversation between the production manager and mr allen the general manager and complete the letter use information from the conversation and from the third letter on page 132 your ref 1 re possible order for 2 dear mr andretti thank you for your letter mr allen has asked 3 reply to your questions your i am pleased to tell you that we will be able to supply the switches within required deliver y period of 4 we are able to offer a 5 on the normal unit price of 6 for orders of 7 or more could you please let us know how many you would need i can also confirm that our products have a 8 guarantee full 9 of any parts that may develop a problem finally payment can be made by 10 or if you prefer by 11 you thank you again for your interest and i look forward to hearing from yours sincerely f sutherland ms fay sutherland production manager bestelec ltd 3 listen again to check your answers');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 65, '4 Write a short email from Mr Andretti in reply to Fay Sutherland’s letter.
 ▸ Thank her for the reply.
 ▸ Place an order for 120 switches.
 ▸ Say that you are looking forward to receiving the order.
 ▸ Say that you will pay on receipt.
Unit 6 65');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 write a short email from mr andretti in reply to fay sutherland s letter thank her for the reply place an order for 120 switches say that you are looking forward to receiving the order say that you will pay on receipt unit 6 65');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 66, 'Period 6 / Writing
1 Look back at Period 5. Remind yourself what has happened by answering the questions.
 1 Who wrote the initial letter?
 2 What was the letter enquiring about?
 3 Who wrote the first reply?
 4 What did Kino Machine Tools order from Bestelec Ltd?
 5 Who wrote the second reply?
2 Read the email. Then discuss the questions in pairs.
SEND
From: Ralph Allen
 Sent: 11 November 12:20
 To: Fay Sutherland
Subject: Kino order payment
Hello Fay
Any idea what’s happening about Kino Machine Tools? We sent the order on time with a request
 for payment within 2 weeks. That was over a month ago. Can you send them another letter and
 ask what the problem is?
Thanks,
Ralph
1 What is the problem?
 2 What possible reasons might there be for the problem?
3 Look at the sentences from Fay’s letter to Kino Machine Tools. Four of the sentences are
 not suitable because they are either too direct, too personal, too informal or don’t give
 enough information. Find these sentences and discuss what is wrong with them.
 This message is about your order.
 I’m writing with reference to your recent order for 120 154/056 switches.
 These were sent on 7th October, together with a request for payment within 2 weeks.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 1 look back at period 5 remind yourself what has happened by answering the questions 1 who wrote the initial letter 2 what was the letter enquiring about 3 who wrote the first reply 4 what did kino machine tools order from bestelec ltd 5 who wrote the second reply 2 read the email then discuss the questions in pairs send from ralph allen sent 11 november 12 20 to fay sutherland subject kino order payment hello fay any idea what s happening about kino machine tools we sent the order on time with a request for payment within 2 weeks that was over a month ago can you send them another letter and ask what the problem is thanks ralph 1 what is the problem 2 what possible reasons might there be for the problem 3 look at the sentences from fay s letter to kino machine tools four of the sentences are not suitable because they are either too direct too personal too informal or don t give enough information find these sentences and discuss what is wrong with them this message is about your order i m writing with reference to your recent order for 120 154 056 switches these were sent on 7th october together with a request for payment within 2 weeks');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 66, 'We notice, however, that we have still not received payment.
 Why haven’t you sent us what you owe?
 You haven’t sent the money yet though.
 To remind you, the full amount was $1,350, including the 10% reduction.
 Please let me know what’s going on at your end.
 If there is a problem, could you contact me as soon as possible please?
66 Unit 6');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'we notice however that we have still not received payment why haven t you sent us what you owe you haven t sent the money yet though to remind you the full amount was 1 350 including the 10 reduction please let me know what s going on at your end if there is a problem could you contact me as soon as possible please 66 unit 6');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 67, 'Period 6 / Writing
4 Write the correct sentences from Activity 3, in the right order, into Ms Sutherland’s letter.
Your ref. ES/001
Re: payment not received
Dear Mr Andretti
Yours sincerely,
F. Sutherland
 Ms Fay Sutherland
 Production Manager
 Bestelec Ltd
5 Write the sentences of Carlo Andretti’s email in the correct order.
 We asked them to transfer the money over two weeks ago.
 It seems there was a misunderstanding with the bank.
 I’m very sorry that you haven’t received payment yet.
 We thought they had done this, but they say they were waiting for the request to be confirmed.
 I’ve made some enquiries and have found the explanation.
 Thanks for your message.
 I’ve now done this and the full amount should be in your account within 3–4 days.
In this Unit you have learnt about:
 ▶▶ business and commerce
▶▶ words and phrases made from the word market
▶▶ reporting orders / instructions, advice and warnings
▶▶ noun phrases made from phrasal verbs
▶▶ causatives (have / get something done)
▶▶ fixed phrases with in or on + noun
▶▶ writing business letters and emails
Unit 6 67');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 4 write the correct sentences from activity 3 in the right order into ms sutherland s letter your ref es 001 re payment not received dear mr andretti yours sincerely f sutherland ms fay sutherland production manager bestelec ltd 5 write the sentences of carlo andretti s email in the correct order we asked them to transfer the money over two weeks ago it seems there was a misunderstanding with the bank i m very sorry that you haven t received payment yet we thought they had done this but they say they were waiting for the request to be confirmed i ve made some enquiries and have found the explanation thanks for your message i ve now done this and the full amount should be in your account within 3 4 days in this unit you have learnt about business and commerce words and phrases made from the word market reporting orders instructions advice and warnings noun phrases made from phrasal verbs causatives have get something done fixed phrases with in or on noun writing business letters and emails unit 6 67');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 68, '7
 UNIT
Only a game?
 1 Look at the pictures.
 Then answer the questions.
 1 Do you know who these people are?
 2 What teams do they play for?
 3 How much do you think they earn?
 4 What kind of life do you think they
 have?
2 Discuss the question in pairs
 or small groups.
 Do you think the salaries of top sports players are too high nowadays?
 Think about:
 ▸ how much they earn ▸ how long their careers last
 ▸ what they have to do in their job ▸ how their salaries compare with
 ▸ how they behave other workers, like doctors or teachers
3 Read the article. Then complete the tasks on page 89.
Are today’s young sports stars overpaid? It’s an
 opinion you’ll often hear repeated, especially in the
 world of football. The figures are astonishing. When
 the Welsh player Gareth Bale joined Real Madrid
 5 in 2013, his reported salary was around £250,000 a
 week or, if you prefer, £13 million a year. So every
 week he earns as much as the average Real supporter
 makes in ten years. This may be an extreme example,
 but there are a lot more footballers around the world
 10 earning almost as much.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '7 unit only a game 1 look at the pictures then answer the questions 1 do you know who these people are 2 what teams do they play for 3 how much do you think they earn 4 what kind of life do you think they have 2 discuss the question in pairs or small groups do you think the salaries of top sports players are too high nowadays think about how much they earn how long their careers last what they have to do in their job how their salaries compare with how they behave other workers like doctors or teachers 3 read the article then complete the tasks on page 89 are today s young sports stars overpaid it s an opinion you ll often hear repeated especially in the world of football the figures are astonishing when the welsh player gareth bale joined real madrid 5 in 2013 his reported salary was around 250 000 a week or if you prefer 13 million a year so every week he earns as much as the average real supporter makes in ten years this may be an extreme example but there are a lot more footballers around the world 10 earning almost as much');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 68, 'It’s a situation that makes some people very angry,
 but those who are infuriated by it often forget what Manchester United manager Alex Ferguson (left) and
 players have to do to get to the top, and the risks captain Bryan Robson (right) welcome new signing Giuliano
 Maiorana at the Cliff training ground in Manchester, 8th
 involved. A new book by Wayne Barton tells the story
 December 1988.
 15 of some of those who fell on the way up. These are');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'it s a situation that makes some people very angry but those who are infuriated by it often forget what manchester united manager alex ferguson left and players have to do to get to the top and the risks captain bryan robson right welcome new signing giuliano maiorana at the cliff training ground in manchester 8th involved a new book by wayne barton tells the story december 1988 15 of some of those who fell on the way up these are');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 68, 'young men who achieved the dream of playing for the 30 young players. At first Giuliano thought the offer of a
 famous club Manchester United, but only had short trial for the world-famous Manchester club was a joke.
 careers, often because of injuries. Take young Tony It wasn’t – only months later, he played his first match at
 Gill, for example, who was on his way to becoming United’s home ground, Old Trafford. He still remembers
 20 a regular first team player when he hurt his leg and the mixture of excitement and terror he felt.
 was never able to recover, or the young forward 35 Unfortunately, he didn’t get on well with the manager,
 Deiniol Graham, who broke his arm and never played and was soon playing in the reserve team. It was in
 professionally again. a reserve match two years later that his knee was
 The list of these tragedies goes on, but the story badly damaged. Soon, at the age of 24, his career
 25 that stands out is that of Giuliano Maiorana. At the was finished. For seven years after that, he couldn’t
 age of 19, he was playing for an amateur team in 40 even watch football. He now works for his family’s
Cambridgeshire, England when he was noticed by business back in Cambridge, moving furniture, and
 one of Manchester United’s many scouts, who was says that he now wishes he hadn’t been so good at
 searching the lower levels of football for promising football when he was young.
68 Unit 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'young men who achieved the dream of playing for the 30 young players at first giuliano thought the offer of a famous club manchester united but only had short trial for the world famous manchester club was a joke careers often because of injuries take young tony it wasn t only months later he played his first match at gill for example who was on his way to becoming united s home ground old trafford he still remembers 20 a regular first team player when he hurt his leg and the mixture of excitement and terror he felt was never able to recover or the young forward 35 unfortunately he didn t get on well with the manager deiniol graham who broke his arm and never played and was soon playing in the reserve team it was in professionally again a reserve match two years later that his knee was the list of these tragedies goes on but the story badly damaged soon at the age of 24 his career 25 that stands out is that of giuliano maiorana at the was finished for seven years after that he couldn t age of 19 he was playing for an amateur team in 40 even watch football he now works for his family s cambridgeshire england when he was noticed by business back in cambridge moving furniture and one of manchester united s many scouts who was says that he now wishes he hadn t been so good at searching the lower levels of football for promising football when he was young 68 unit 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 69, 'Period 1 / Reading and comprehension
1 Find words or phrases in the text that have these meanings.
 1 very surprising (paragraph 1)
 2 made very angry (paragraph 2)
 3 sad stories (paragraph 3)
 4 not professional (paragraph 3)
 5 having future possibilities (paragraph 3)
 6 test (paragraph 3)
 7 great fear (paragraph 3)
 8 have a good relationship (paragraph 4)
 9 second choice (paragraph 4)
2 Use the words and phrases in Part 1 to complete the sentences below.
 1 This plan isn’t perfect yet, but it’s a very start.
 2 The idea of speaking in front of hundreds of people fills me with .
 3 That player is really . I can’t believe how good he is.
 4 We quite well, but we’re not really close friends.
 5 They agreed to employ him for a period to see if he was suitable.
 6 What happened was quite sad, but it wasn’t really a .
 7 He may only be an player now, but he has a bright future.
 8 It’s a good idea to have a plan in case the first one doesn’t work.
 9 I was by the rude comments in his article.
3 Answer the questions.
 1 What nationality is Gareth Bale?
2 What is a common reason why young players stop playing?
3 What did Giuliano Maiorana think when he was first asked to play for Manchester United?
4 How did he feel the first time he played for Manchester United?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 1 find words or phrases in the text that have these meanings 1 very surprising paragraph 1 2 made very angry paragraph 2 3 sad stories paragraph 3 4 not professional paragraph 3 5 having future possibilities paragraph 3 6 test paragraph 3 7 great fear paragraph 3 8 have a good relationship paragraph 4 9 second choice paragraph 4 2 use the words and phrases in part 1 to complete the sentences below 1 this plan isn t perfect yet but it s a very start 2 the idea of speaking in front of hundreds of people fills me with 3 that player is really i can t believe how good he is 4 we quite well but we re not really close friends 5 they agreed to employ him for a period to see if he was suitable 6 what happened was quite sad but it wasn t really a 7 he may only be an player now but he has a bright future 8 it s a good idea to have a plan in case the first one doesn t work 9 i was by the rude comments in his article 3 answer the questions 1 what nationality is gareth bale 2 what is a common reason why young players stop playing 3 what did giuliano maiorana think when he was first asked to play for manchester united 4 how did he feel the first time he played for manchester united');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 69, '5 How does he feel now when he looks back on his football career?
 A He is sorry that he was ever successful.
 B He is happier now, working for his family.
 C He feels proud of what he achieved.
 6 Does the writer feel angry about football stars’ salaries?
 A He is a little bit angry that they are paid so much.
 B He realises that being a professional footballer is not an easy life.
 C He thinks other professions should be paid as much.
Unit 7 69');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 how does he feel now when he looks back on his football career a he is sorry that he was ever successful b he is happier now working for his family c he feels proud of what he achieved 6 does the writer feel angry about football stars salaries a he is a little bit angry that they are paid so much b he realises that being a professional footballer is not an easy life c he thinks other professions should be paid as much unit 7 69');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 70, 'Period 2 / Reading and comprehension
1 Discuss the question in pairs or small groups.
 Which of these sports are included in the Olympic Games?
synchronised swimming speed walking baseball
golf rugby squash
2 Read the text quickly to find the answers to the question in Activity 1.
There are limits to how many sports can be included in the Olympic Games. In the 2012 Summer Games,
 there were 26, and the International Olympic Committee (IOC) have added two more for 2016 (golf and
 rugby sevens). There are various criteria that the IOC bases its decisions on, but the most important is
 probably international popularity. Sports tend to get included if they have a tradition and are played
 5 and watched by enough people in enough countries.
This leads to some interesting questions. Why, for example, was baseball included from 1984, but then
 dropped for 2012? Although some think it is only popular in the USA, it actually has a large following
 in South America and Asia too. The main reason for leaving it out, according to some, is a combination
 of geography and politics: there is little interest in the sport in Europe, and European members are in a
 10 majority on the IOC.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 discuss the question in pairs or small groups which of these sports are included in the olympic games synchronised swimming speed walking baseball golf rugby squash 2 read the text quickly to find the answers to the question in activity 1 there are limits to how many sports can be included in the olympic games in the 2012 summer games there were 26 and the international olympic committee ioc have added two more for 2016 golf and rugby sevens there are various criteria that the ioc bases its decisions on but the most important is probably international popularity sports tend to get included if they have a tradition and are played 5 and watched by enough people in enough countries this leads to some interesting questions why for example was baseball included from 1984 but then dropped for 2012 although some think it is only popular in the usa it actually has a large following in south america and asia too the main reason for leaving it out according to some is a combination of geography and politics there is little interest in the sport in europe and european members are in a 10 majority on the ioc');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 70, 'Of the other sports not (yet) included, one that stands out is squash. It has a long tradition and is played
 all over the world. It’s also more obviously a real sport than some other Olympic ‘sports’. In fact, it’s
 more mysterious why certain sports are included. Take speed walking, for example, a long-standing
 Olympic regular. The rules say that the athletes have to have both feet in contact with the ground at all
 15 times, and must keep their legs straight. The result, to me at least, looks very silly.
More importantly, it breaks one of my two personal rules for judging serious sports because it puts
 artificial limits on what can be done. This is why I can’t take any sport seriously if it involves doing
 something in water that is more naturally done out of water. My other rule is that the scoring has to be
 objective and measurable, not a matter of opinion. And of course both of these criteria would rule out
 20 everyone’s favourite example of an Olympic non-sport: synchronised swimming.
70 Unit 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'of the other sports not yet included one that stands out is squash it has a long tradition and is played all over the world it s also more obviously a real sport than some other olympic sports in fact it s more mysterious why certain sports are included take speed walking for example a long standing olympic regular the rules say that the athletes have to have both feet in contact with the ground at all 15 times and must keep their legs straight the result to me at least looks very silly more importantly it breaks one of my two personal rules for judging serious sports because it puts artificial limits on what can be done this is why i can t take any sport seriously if it involves doing something in water that is more naturally done out of water my other rule is that the scoring has to be objective and measurable not a matter of opinion and of course both of these criteria would rule out 20 everyone s favourite example of an olympic non sport synchronised swimming 70 unit 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 71, 'Period 2 / Reading and comprehension
3 Replace the underlined parts of the sentences with words from the text.
 (The sentences are in the same order as the words in the text.)
 1 What are the reasons or qualifications for being accepted on the course?
 2 When he read the team list, he saw that he had been left out.
 3 It’s an unusual mixture of flavours, but it tastes good.
 4 I can’t choose between them. There’s no way of deciding which is acceptable.
 5 We need to look at the facts and reach a decision that is not based on personal opinions.
 6 He’s not a clear choice, but I wouldn’t say it’s impossible to include the young player.
4 Read the text again and choose the best title for each paragraph.
 (There is one title that you don’t need.)
 A Two examples of strange decisions paragraph
 B What makes an Olympic sport? paragraph
 C How the IOC works paragraph
 D My own criteria paragraph
 E A change of mind paragraph
5 Decide if the statements are TRUE or FALSE according to the text.
 1 Golf was not included in the 2012 Olympic Games.
 TRUE FALSE
 2 Baseball is popular in some European countries.
 TRUE FALSE
 3 The writer suggests speed walking should not be included in the Olympics.
 TRUE FALSE
 4 The writer gives clear reasons why some activities are not serious sports.
 TRUE FALSE
6 What do the pronouns highlighted in the text refer to?
 1 they (line 4)
 2 it (line 7)
 3 It (line 11)
 4 it (line 16)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 3 replace the underlined parts of the sentences with words from the text the sentences are in the same order as the words in the text 1 what are the reasons or qualifications for being accepted on the course 2 when he read the team list he saw that he had been left out 3 it s an unusual mixture of flavours but it tastes good 4 i can t choose between them there s no way of deciding which is acceptable 5 we need to look at the facts and reach a decision that is not based on personal opinions 6 he s not a clear choice but i wouldn t say it s impossible to include the young player 4 read the text again and choose the best title for each paragraph there is one title that you don t need a two examples of strange decisions paragraph b what makes an olympic sport paragraph c how the ioc works paragraph d my own criteria paragraph e a change of mind paragraph 5 decide if the statements are true or false according to the text 1 golf was not included in the 2012 olympic games true false 2 baseball is popular in some european countries true false 3 the writer suggests speed walking should not be included in the olympics true false 4 the writer gives clear reasons why some activities are not serious sports true false 6 what do the pronouns highlighted in the text refer to 1 they line 4 2 it line 7 3 it line 11 4 it line 16');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 71, '7 Discuss the questions in pairs or small groups.
 1 Do you agree with the writer’s reasons in the last paragraph for taking a sport seriously?
 Why? / Why not?
 2 Can you think of other examples of sports that are not really serious?
 3 What other sports should or shouldn’t be included in the Olympic Games?
Unit 7 71');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '7 discuss the questions in pairs or small groups 1 do you agree with the writer s reasons in the last paragraph for taking a sport seriously why why not 2 can you think of other examples of sports that are not really serious 3 what other sports should or shouldn t be included in the olympic games unit 7 71');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 72, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then complete the grammar rules.
Examples
 The manager told me not to try and reach impossible balls, but I didn’t listen
 and got injured. I wish I’d listened to his advice.
 We lost the match because we were overconfident.
 I wish we hadn’t been so confident.
 The player was very expensive, but he’s only scored one goal in twenty matches.
 They regret paying so much for him.
 He didn’t work very hard at school and failed his exams.
 He regrets not working harder.
Complete the grammar rules
 1 To talk about things we did wrong in the past, we can use the verb
 wish + the tense.
 2 We can use the verb regret + the form to express
 the same idea.
 3 To make negative sentences with wish and regret, we add the word
 not the second verb.
2 Match what the people say 1–6 with the responses a–f.
 1 I thought it was the right thing to do at the time. a I know. I wish we’d brought our coats.
 2 I wish you hadn’t told him what I said. b Don’t worry. I’m sure it’ll be worth it in the end.
 3 It’s colder than I expected. c Not if he makes a lot of money as a football star.
 4 I think he’ll regret not going to university. d Oh dear. I wish we’d checked before we came.
 5 I wish I hadn’t spent so much time on this work. e Why? I didn’t know it was a secret.
 6 The post office is closed. We’ve walked all this f Maybe, but you regret doing it now, don’t you?
 way for nothing.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then complete the grammar rules examples the manager told me not to try and reach impossible balls but i didn t listen and got injured i wish i d listened to his advice we lost the match because we were overconfident i wish we hadn t been so confident the player was very expensive but he s only scored one goal in twenty matches they regret paying so much for him he didn t work very hard at school and failed his exams he regrets not working harder complete the grammar rules 1 to talk about things we did wrong in the past we can use the verb wish the tense 2 we can use the verb regret the form to express the same idea 3 to make negative sentences with wish and regret we add the word not the second verb 2 match what the people say 1 6 with the responses a f 1 i thought it was the right thing to do at the time a i know i wish we d brought our coats 2 i wish you hadn t told him what i said b don t worry i m sure it ll be worth it in the end 3 it s colder than i expected c not if he makes a lot of money as a football star 4 i think he ll regret not going to university d oh dear i wish we d checked before we came 5 i wish i hadn t spent so much time on this work e why i didn t know it was a secret 6 the post office is closed we ve walked all this f maybe but you regret doing it now don t you way for nothing');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 72, '3 Look at the situations below. Then write a sentence for each, using wish or regret.
 Examples: He had a chance to pass the ball, but didn’t do it.
 He wishes he’d passed / He regrets not passing the ball when he had the chance.
1 He didn’t listen to his father’s advice.
 He wishes .
 2 I ate a lot of food before going to bed.
 I regret so much .
 3 I was very lazy when I was younger.
 I wish .
 4 They didn’t buy a new defender last season.
 They regret .
 5 She bought a lot of expensive clothes.
 She wishes .
72 Unit 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '3 look at the situations below then write a sentence for each using wish or regret examples he had a chance to pass the ball but didn t do it he wishes he d passed he regrets not passing the ball when he had the chance 1 he didn t listen to his father s advice he wishes 2 i ate a lot of food before going to bed i regret so much 3 i was very lazy when i was younger i wish 4 they didn t buy a new defender last season they regret 5 she bought a lot of expensive clothes she wishes 72 unit 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 73, 'Period 3 / Language and vocabulary study
4 Look at the examples. Then answer the questions.
Examples
 I think football players are overpaid.
 A nurse’s work is hard and useful, but their salaries are low. I think they’re
 underpaid.
1 What meaning does the prefix over add to the word paid in the first sentence?
 A above B too much C very well
 2 What meaning does under add as a prefix in the second sentence?
 A badly B below C not enough
5 Complete the sentences using the words in the box to make other words beginning
 with over.
 charge work confident rated cook
1 Don’t buy tickets from strangers outside the stadium. They often you.
 2 Don’t be . You never know when something might go wrong.
 3 I don’t think they’re as good as people say. They’re .
 4 If you the meat, it will be hard to eat.
 5 When people , they may get very tired.
6 Now write new sentences with the same words, but this time using under to give the
 opposite meanings.
 Example: He’s angry because he thinks he’s underpaid for the work he does.
Period 4 / Language and vocabulary study
1 Look at the example. Then complete the grammar rule.
Example
 The referee made two mistakes: he should have sent the City captain off in the first
 half, but he shouldn’t have sent the United defender off in the second half.
Complete the grammar rule
 To criticise someone’s (or your own) past actions or decisions, we use should
 (not) + the infinitive form of the verb + the
 of the main verb.
Unit 7 73');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 4 look at the examples then answer the questions examples i think football players are overpaid a nurse s work is hard and useful but their salaries are low i think they re underpaid 1 what meaning does the prefix over add to the word paid in the first sentence a above b too much c very well 2 what meaning does under add as a prefix in the second sentence a badly b below c not enough 5 complete the sentences using the words in the box to make other words beginning with over charge work confident rated cook 1 don t buy tickets from strangers outside the stadium they often you 2 don t be you never know when something might go wrong 3 i don t think they re as good as people say they re 4 if you the meat it will be hard to eat 5 when people they may get very tired 6 now write new sentences with the same words but this time using under to give the opposite meanings example he s angry because he thinks he s underpaid for the work he does period 4 language and vocabulary study 1 look at the example then complete the grammar rule example the referee made two mistakes he should have sent the city captain off in the first half but he shouldn t have sent the united defender off in the second half complete the grammar rule to criticise someone s or your own past actions or decisions we use should not the infinitive form of the verb the of the main verb unit 7 73');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 74, 'Period 4 / Language and vocabulary study
2 Complete the sentences using should / shouldn’t have + the past participle of the verbs
 in brackets.
 1 I knew he’d forget about the meeting. I him. (remind)
 2 I so long. Now I’ve missed the last bus. (stay)
 3 You me for the money instead of borrowing it from the bank. (ask)
 4 I know she was angry, but she still at me. (shout)
 5 Look at all this traffic. I knew we this way. (come)
 6 It’s getting dark. We half an hour ago. (leave)
3 Read about Mark’s football career. Then write sentences about what he should
 or shouldn’t have done. Read aloud some of your sentences.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 2 complete the sentences using should shouldn t have the past participle of the verbs in brackets 1 i knew he d forget about the meeting i him remind 2 i so long now i ve missed the last bus stay 3 you me for the money instead of borrowing it from the bank ask 4 i know she was angry but she still at me shout 5 look at all this traffic i knew we this way come 6 it s getting dark we half an hour ago leave 3 read about mark s football career then write sentences about what he should or shouldn t have done read aloud some of your sentences');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 74, 'Looking back on his career, Mark can see he made a lot of mistakes. He was good at sport, especially
 basketball, but he chose to play football because he thought he could make more money. ‘Basically,’ he
 says, ‘I was greedy, and I didn’t listen to other people’s advice.’ When he was at school, he spent a lot of
 time playing sport instead of studying. He left school early to try and become a professional footballer,
 5 and didn’t go to university. He played for a small team in his home town and was happy there, but left
 to join a bigger club in the city. It wasn’t a successful move, though. ‘I was overconfident and didn’t
 try hard enough to get on with the manager and the other players, so I was never popular.’ Then, in
 a training match, he jumped to reach a high ball. ‘It was too high really,’ he explains, ‘a long way over
 my head. I landed badly and broke my shoulder.’ He never recovered, and hasn’t played professional
 10 football since that day.
Example: He should have chosen basketball.
 ⌘ Pronunciation reminder
 When we say should have and
 shouldn’t have, the word should
 has a strong stress. All the words
 in the phrase are joined together,
 and have is pronounced like the e
 in ‘broken’, not like the a in ‘man’.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'looking back on his career mark can see he made a lot of mistakes he was good at sport especially basketball but he chose to play football because he thought he could make more money basically he says i was greedy and i didn t listen to other people s advice when he was at school he spent a lot of time playing sport instead of studying he left school early to try and become a professional footballer 5 and didn t go to university he played for a small team in his home town and was happy there but left to join a bigger club in the city it wasn t a successful move though i was overconfident and didn t try hard enough to get on with the manager and the other players so i was never popular then in a training match he jumped to reach a high ball it was too high really he explains a long way over my head i landed badly and broke my shoulder he never recovered and hasn t played professional 10 football since that day example he should have chosen basketball pronunciation reminder when we say should have and shouldn t have the word should has a strong stress all the words in the phrase are joined together and have is pronounced like the e in broken not like the a in man');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 74, '4 Discuss the questions in pairs or small groups.
 1 Are there any times in your life when you made the wrong decision? I wish I’d paid more
 Tell your partners using I wish I had / hadn’t … and I regret + -ing. attention in class
 2 What should you have done instead? when I was younger.
I regret buying this
 mobile phone because it
 doesn’t work very well. I should’ve done more
 research before I bought it.
74 Unit 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 discuss the questions in pairs or small groups 1 are there any times in your life when you made the wrong decision i wish i d paid more tell your partners using i wish i had hadn t and i regret ing attention in class 2 what should you have done instead when i was younger i regret buying this mobile phone because it doesn t work very well i should ve done more research before i bought it 74 unit 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 75, 'Period 5 / Integrated skills
1 Match the words and phrases about football with their meanings.
 WORDS / PHRASES MEANINGS
 1 referee a final score
 2 result b attempt to get the ball from another player
 3 defend c player whose main job is scoring goals
 4 attack d send a player off the pitch
 5 striker e goal that makes the scores level
 6 challenge f attempt to score a goal
 7 show the red card g person who controls the game
 8 equaliser h try to stop the other team from scoring
2 Listen to the conversation. Then answer the questions.
 1 Who was the match between?
 2 What was the final score?
3 Read a newspaper report of the same match. Then listen to the conversation again.
 Find one opinion that is different from the woman’s.
THE DAILY NEWS Wednesday 27 Feb 20—');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 match the words and phrases about football with their meanings words phrases meanings 1 referee a final score 2 result b attempt to get the ball from another player 3 defend c player whose main job is scoring goals 4 attack d send a player off the pitch 5 striker e goal that makes the scores level 6 challenge f attempt to score a goal 7 show the red card g person who controls the game 8 equaliser h try to stop the other team from scoring 2 listen to the conversation then answer the questions 1 who was the match between 2 what was the final score 3 read a newspaper report of the same match then listen to the conversation again find one opinion that is different from the woman s the daily news wednesday 27 feb 20');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 75, '1 Well, there were several talking points in 3 In the second half, it was in fact a United
 this exciting match, but unfortunately they player who was sent off. The challenge by
 involve decisions made by the referee. He the French defender Chinon didn’t look as
 had several decisions to make that probably bad as Morgan’s earlier one, but the referee
 had an effect on the result, and I’m sorry to showed him the red card. The game seemed
 say I don’t believe he got all of them right. to be City’s to win. But playing the rest of
 2 City took the lead after only five minutes, the match with only ten men seemed to make
 and they looked comfortable defending it. United play harder, and finally Mumford
 Towards the end of the first half, though, himself managed to get a late equaliser. So
 their captain Morgan was lucky to stay on maybe that was some kind of justice.
 the pitch after a challenge on the United 4 In fact, they would surely have won if
 striker Mumford. It could easily have caused their very expensive star player Romero
 a serious injury, but luckily Mumford was hadn’t missed a goal in the last minute. He’s
 able to continue after treatment. The referee now scored only twice since joining the club
 awarded a free kick, but in my opinion, he nearly six months ago. Are United starting
 should have sent Morgan off. to regret paying so much for him?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '1 well there were several talking points in 3 in the second half it was in fact a united this exciting match but unfortunately they player who was sent off the challenge by involve decisions made by the referee he the french defender chinon didn t look as had several decisions to make that probably bad as morgan s earlier one but the referee had an effect on the result and i m sorry to showed him the red card the game seemed say i don t believe he got all of them right to be city s to win but playing the rest of 2 city took the lead after only five minutes the match with only ten men seemed to make and they looked comfortable defending it united play harder and finally mumford towards the end of the first half though himself managed to get a late equaliser so their captain morgan was lucky to stay on maybe that was some kind of justice the pitch after a challenge on the united 4 in fact they would surely have won if striker mumford it could easily have caused their very expensive star player romero a serious injury but luckily mumford was hadn t missed a goal in the last minute he s able to continue after treatment the referee now scored only twice since joining the club awarded a free kick but in my opinion he nearly six months ago are united starting should have sent morgan off to regret paying so much for him');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 75, '4 Match the paragraphs of the report with the headings A–E.
 (There is one heading that you don’t need,)
 A A question for further discussion paragraph
 B A general opinion of the match paragraph
 C Which team played best? paragraph
 D The main event of the first part paragraph
 E A fair result in the end? paragraph
 Unit 7 75');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 match the paragraphs of the report with the headings a e there is one heading that you don t need a a question for further discussion paragraph b a general opinion of the match paragraph c which team played best paragraph d the main event of the first part paragraph e a fair result in the end paragraph unit 7 75');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 76, 'Period 6 / Writing
1 Complete the email from a friend, using the structure and joining words in the box.
 or because anyway but first which even every
SEND
Hi
I’ve got some great news to tell you, (1) some good and some bad actually.
(2) the good part: last week I was chosen as captain of the school team! It’s really exciting,
 (3) at the same time I must say I feel a bit frightened. (4) time something goes wrong,
 everyone will blame me, (5) if it’s not my fault. Still, I suppose that’s all part of being the captain.
Last week, I played my first match as captain. We won 3–1, (6) was good, but here comes the bad part:
 I hurt my leg. It was my own fault (7) I was overconfident, trying too hard to score an amazing goal.
 (8) , the problem is that I don’t think I’ll be able to play in the next match.
Enough about me. How are things with you? Please let me know how you’re doing.
Bye for now,
Fawzi
2 Write a reply to Fawzi’s email. Say what you think about his news, and tell him some good
 and bad news of your own.
SEND
Hi Fawzi,
 I was pleased to hear .
But .
Actually, I’ve got some good and bad news too. First, .
The problem is that .
Anyway, .
Bye
76 Unit 7');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 1 complete the email from a friend using the structure and joining words in the box or because anyway but first which even every send hi i ve got some great news to tell you 1 some good and some bad actually 2 the good part last week i was chosen as captain of the school team it s really exciting 3 at the same time i must say i feel a bit frightened 4 time something goes wrong everyone will blame me 5 if it s not my fault still i suppose that s all part of being the captain last week i played my first match as captain we won 3 1 6 was good but here comes the bad part i hurt my leg it was my own fault 7 i was overconfident trying too hard to score an amazing goal 8 the problem is that i don t think i ll be able to play in the next match enough about me how are things with you please let me know how you re doing bye for now fawzi 2 write a reply to fawzi s email say what you think about his news and tell him some good and bad news of your own send hi fawzi i was pleased to hear but actually i ve got some good and bad news too first the problem is that anyway bye 76 unit 7');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 77, 'Period 6 / Writing
3 Work in pairs. Tell your partner about a sporting event you have seen (live or on TV).
 If you don’t watch sport, choose a different kind of event, like a concert.
 ▸ Explain the situation.
 ▸ Say what happened during the match / event.
 ▸ Give your opinion of what happened.
4 Write a report of an event for a school magazine (it doesn’t have to be a football match or
 even a real event). Use these questions to help you plan your report.
 Paragraph 1 What was the match / event like in general?
 Were there any particular ‘talking points’?
 Paragraph 2 What happened during the match / event?
 What was your opinion of the things that happened?
 Paragraph 3 What was the result / how did the event end?
 What was your general opinion?
 Paragraph 4 What conclusion(s) can you draw from the event / match?
OUR SCHOOL – SPORTS REVIEW Wednesday 27 Feb 20—
This was
At first,
At the end,
In general, I thought
In this Unit you have learnt about:
 ▶▶ sport
▶▶ past wishes and regrets
▶▶ should(n’t) + have + past participle
▶▶ prefixes (under- and over-)
▶▶ writing personal emails
▶▶ writing match / event (to give match / event) reports
Unit 7 77');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 3 work in pairs tell your partner about a sporting event you have seen live or on tv if you don t watch sport choose a different kind of event like a concert explain the situation say what happened during the match event give your opinion of what happened 4 write a report of an event for a school magazine it doesn t have to be a football match or even a real event use these questions to help you plan your report paragraph 1 what was the match event like in general were there any particular talking points paragraph 2 what happened during the match event what was your opinion of the things that happened paragraph 3 what was the result how did the event end what was your general opinion paragraph 4 what conclusion s can you draw from the event match our school sports review wednesday 27 feb 20 this was at first at the end in general i thought in this unit you have learnt about sport past wishes and regrets should n t have past participle prefixes under and over writing personal emails writing match event to give match event reports unit 7 77');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 78, 'PROGRESS TEST 2 (UNITS 5–7) Progress test 2 Period 1
Reading
 1 Read the text about leadership. Five sentences are missing from the text. Show which gap
 they should go in by writing the correct letters (A–E).
 A Of course there are personal qualities that are needed. D This is not the same as being popular.
 B One thing, though, is true in all fields, at any level. E But the two fields have many similarities.
 C There’s a difference between leading and managing.
Until recently, business experts looking for examples of leadership tended to focus on great army leaders
 or politicians of the past; the comparison between business and sport was often missed. (1) After all, if
 you’re competing in markets, what better place is there to look for leadership qualities than in professional
 sport, which is all about competition?
 5 In both business and in sport, the simple answer to the question of what makes a great leader is: success.
 How to achieve it is rather less simple. (2) You have to be confident, determined and so on. But there
 isn’t one type of person who fits every situation and these personal qualities are not enough in themselves.
 (3) Leadership is about establishing a direction for the group to follow. Management is more about
 keeping them going in that direction. Leadership without management results in rushing towards new
 10 goals without worrying about how you reach them. In contrast, management without leadership means');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 units 5 7 progress test 2 period 1 reading 1 read the text about leadership five sentences are missing from the text show which gap they should go in by writing the correct letters a e a of course there are personal qualities that are needed d this is not the same as being popular b one thing though is true in all fields at any level e but the two fields have many similarities c there s a difference between leading and managing until recently business experts looking for examples of leadership tended to focus on great army leaders or politicians of the past the comparison between business and sport was often missed 1 after all if you re competing in markets what better place is there to look for leadership qualities than in professional sport which is all about competition 5 in both business and in sport the simple answer to the question of what makes a great leader is success how to achieve it is rather less simple 2 you have to be confident determined and so on but there isn t one type of person who fits every situation and these personal qualities are not enough in themselves 3 leadership is about establishing a direction for the group to follow management is more about keeping them going in that direction leadership without management results in rushing towards new 10 goals without worrying about how you reach them in contrast management without leadership means');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 78, 'that everything tends to stay as it is. You need to change between the two according to the situation.
 (4) What great leaders do is express their personal qualities through others. They do this through
 teamwork, understanding and communication, and the more you develop these skills, the more successful
 you will be. It’s also true that, despite what people say about ‘born leaders’, these skills can be learnt.
 15 Good leaders have to express what the team or organisation wants. (5) Some team members will
 always be unhappy if a new manager turns everything around and changes systems that everyone is used
 to. But if it’s clear to everyone that the success of the team is the final aim, they will put their worries to one
 side, and when success comes they will disappear.
2 Decide whether the statements are TRUE or FALSE.
 1 Experts have tended to find examples of leadership in fields other than sport. TRUE    FALSE
 2 All great leaders are likely to be the same kind of people. TRUE    FALSE
 3 In some situations, leadership is more important than management. TRUE    FALSE
 4 In some fields, leaders can succeed without team-working skills. TRUE    FALSE
 5 New managers sometimes want to introduce big changes. TRUE    FALSE
3 What do these words, highlighted in the text, refer to?
 1 it (line 6) 4 They (line 12)
 2 them (line 9) 5 they (line 18)
 3 them (line 10)
20/15 marks
78');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'that everything tends to stay as it is you need to change between the two according to the situation 4 what great leaders do is express their personal qualities through others they do this through teamwork understanding and communication and the more you develop these skills the more successful you will be it s also true that despite what people say about born leaders these skills can be learnt 15 good leaders have to express what the team or organisation wants 5 some team members will always be unhappy if a new manager turns everything around and changes systems that everyone is used to but if it s clear to everyone that the success of the team is the final aim they will put their worries to one side and when success comes they will disappear 2 decide whether the statements are true or false 1 experts have tended to find examples of leadership in fields other than sport true false 2 all great leaders are likely to be the same kind of people true false 3 in some situations leadership is more important than management true false 4 in some fields leaders can succeed without team working skills true false 5 new managers sometimes want to introduce big changes true false 3 what do these words highlighted in the text refer to 1 it line 6 4 they line 12 2 them line 9 5 they line 18 3 them line 10 20 15 marks 78');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 79, 'Progress test 2 Period 2
Vocabulary/Language study
1 Match the words in the box with their meanings. Then use outweigh amateur
 the words to complete the sentences. currently distribute
 at the moment send to different places infuriated
 very angry be more important than
 not professional
 1 The pictures were all taken by photographers, but they were very good.
 2 There are some problems with the idea, but I think the advantages them.
 3 We need to print the notices and then them to as many people as possible.
 4 She’s by the way her sister uses her things without asking her first.
 5 He is working for an oil company, but is trying to get a different job.
2 Complete the sentences with a word or phrase in the box. marketing market research
 1 He filled his house with expensive, furniture. upmarket
 2 The company has a large department, with over
 20 people working in it.
 3 It’s important to do lots of to see who might buy the
 new product.
3 Complete the sentences with a phrase made from in or on business advance
 + a word in the box. writing time (x2) debt
1 We bought tickets in case there weren’t any left on the day.
 2 I’m sorry, but the manager is away until next Thursday.
 3 I hope we get there to see the beginning of the film.
 4 He borrowed a lot of money and now he’s .
 5 I can’t agree to this on the phone; I need to see it .
 6 She’s always , never late even by a minute.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 2 vocabulary language study 1 match the words in the box with their meanings then use outweigh amateur the words to complete the sentences currently distribute at the moment send to different places infuriated very angry be more important than not professional 1 the pictures were all taken by photographers but they were very good 2 there are some problems with the idea but i think the advantages them 3 we need to print the notices and then them to as many people as possible 4 she s by the way her sister uses her things without asking her first 5 he is working for an oil company but is trying to get a different job 2 complete the sentences with a word or phrase in the box marketing market research 1 he filled his house with expensive furniture upmarket 2 the company has a large department with over 20 people working in it 3 it s important to do lots of to see who might buy the new product 3 complete the sentences with a phrase made from in or on business advance a word in the box writing time x2 debt 1 we bought tickets in case there weren t any left on the day 2 i m sorry but the manager is away until next thursday 3 i hope we get there to see the beginning of the film 4 he borrowed a lot of money and now he s 5 i can t agree to this on the phone i need to see it 6 she s always never late even by a minute');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 79, '4 Match words 1–6 with a–f in the box to make
 1 break a down
 noun phrases. Then use the phrases to replace the
 2 take b over
 words in brackets.
 3 break c by
 1 There was a problem with the plane just after 4 cut d off
 (leaving the ground). 5 stand e back
 6 take f through
 2 Sorry we’re late, but we had a
 (problem with the car’s engine).
 3 There’s been a (reduction) in government spending this year.
 4 Some jobs were lost after the (getting control) by the other company.
 5 After months of work, the police had a (sudden solution to the problem).
 6 We need to have another plan as a (second possibility) in case of problems.
79');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 match words 1 6 with a f in the box to make 1 break a down noun phrases then use the phrases to replace the 2 take b over words in brackets 3 break c by 1 there was a problem with the plane just after 4 cut d off leaving the ground 5 stand e back 6 take f through 2 sorry we re late but we had a problem with the car s engine 3 there s been a reduction in government spending this year 4 some jobs were lost after the getting control by the other company 5 after months of work the police had a sudden solution to the problem 6 we need to have another plan as a second possibility in case of problems 79');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 80, 'Progress test 2 Period 2
5 Rewrite the sentences including the word in brackets.
 1 ‘You’d better not go there alone,’ he told me. (warned)
2 ‘I think you should get a new computer,’ he told her. (advised)
3 ‘It’s not a good idea to wait too long before deciding,’ he told me (warned / against)
4 ‘Don’t accept the first offer you get,’ my father said. (advised)
6 Add question tags to the sentences.
 1 That wasn’t a very good idea, ?
 2 She’s a very confident woman, ?
 3 We haven’t seen him for a long time, ?
 4 You spoke to her yesterday, ?
 5 The students ask a lot of questions, ?
7 Change the direct questions into reported / indirect questions.
 1 ‘What do you want?’
 He asked me .
 2 ‘Where are you going?’
 The teacher asked him .
 3 ‘Have the children finished watching TV?
 I asked .
 4 ‘Which one do you prefer?’
 The assistant asked her .
 5 ‘Did someone tell you the answer?’
 She asked him .
8 Rewrite the sentences in two ways, beginning with the words given.
 1 I didn’t follow my parents’ advice.
 I should .
 I wish .
 2 He accepted the offer of a low-paid job.
 He regrets .
 He wishes .
 3 She didn’t buy it when she had the chance.
 She regrets .
 She should .
25 marks
Writing
801 Read the letter and write a reply.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 2 5 rewrite the sentences including the word in brackets 1 you d better not go there alone he told me warned 2 i think you should get a new computer he told her advised 3 it s not a good idea to wait too long before deciding he told me warned against 4 don t accept the first offer you get my father said advised 6 add question tags to the sentences 1 that wasn t a very good idea 2 she s a very confident woman 3 we haven t seen him for a long time 4 you spoke to her yesterday 5 the students ask a lot of questions 7 change the direct questions into reported indirect questions 1 what do you want he asked me 2 where are you going the teacher asked him 3 have the children finished watching tv i asked 4 which one do you prefer the assistant asked her 5 did someone tell you the answer she asked him 8 rewrite the sentences in two ways beginning with the words given 1 i didn t follow my parents advice i should i wish 2 he accepted the offer of a low paid job he regrets he wishes 3 she didn t buy it when she had the chance she regrets she should 25 marks writing 801 read the letter and write a reply');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 81, 'Progress test 2 Period 3
In your reply:
▸ apologise for the problem
▸ give an explanation Dear Sir / Madam,
▸ say what you have done to solve the problem
 I am writing in connection with your recent order.
 The order was delivered ten weeks ago, with a
 request for payment within a month. Could you
 please contact me as soon as possible to make the
 situation clear?
Yours faithfully
J. Bridges
 James Bridges
 Accounts Department
Dear Mr Bridges,
5 marks
81');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'progress test 2 period 3 in your reply apologise for the problem give an explanation dear sir madam say what you have done to solve the problem i am writing in connection with your recent order the order was delivered ten weeks ago with a request for payment within a month could you please contact me as soon as possible to make the situation clear yours faithfully j bridges james bridges accounts department dear mr bridges 5 marks 81');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 82, '8
 UNIT
Different places, different ways
 1 Read the definition. Then discuss the question below
 culture (noun): the beliefs, habits,
 in pairs or small groups. and ways of life shared by a
 particular group of people
 What do you think are the main things that go together to make
 the culture of Palestinians?
2 Read the text. Then complete the tasks on page 113.
MODERN LIVING
Clinging to culture
 Almost everything in New York was English, so he managed fairly well. My aunt,
 different. We were used to living in an area though, never got used to life in America.
 where everyone knew everyone else’s I now realise that this was mostly a choice
 business, but here no one seemed to take any 30 she made herself. She refused to learn any
5 notice even of their neighbours. Instead of English, so she found herself stuck in the house
 having a common culture, the people around most of the time, only going out to buy ‘food like
 us dressed in different styles, ate different we had at home’, for which she would walk miles
 kinds of food, even spoke different languages. rather than use the stores in the neighbourhood.
 It was a complete puzzle to me how they 35 She also refused to make any changes to the');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '8 unit different places different ways 1 read the definition then discuss the question below culture noun the beliefs habits in pairs or small groups and ways of life shared by a particular group of people what do you think are the main things that go together to make the culture of palestinians 2 read the text then complete the tasks on page 113 modern living clinging to culture almost everything in new york was english so he managed fairly well my aunt different we were used to living in an area though never got used to life in america where everyone knew everyone else s i now realise that this was mostly a choice business but here no one seemed to take any 30 she made herself she refused to learn any 5 notice even of their neighbours instead of english so she found herself stuck in the house having a common culture the people around most of the time only going out to buy food like us dressed in different styles ate different we had at home for which she would walk miles kinds of food even spoke different languages rather than use the stores in the neighbourhood it was a complete puzzle to me how they 35 she also refused to make any changes to the');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 82, '10 could be so various yet still call themselves tiny apartment we rented, apart from spending
 Americans. hours keeping it clean. This meant that it was
 I was born in 1942, so I must have been very hot in the summer and freezing in winter.
 about six or seven when the 1948 catastrophe I’m sure we could have afforded a fridge, but
 (Nakba) happened. As a result, thousands of 40 she wouldn’t have one, preferring to keep
15 Palestinian families, including mine, were things cool in the traditional way.
 forced to leave Palestine. We spent a short At the time, I remember feeling annoyed
 time in Jordan before we children were taken with her stubborn attitude, but now, looking
 to America by our aunt and uncle. Being back, I know I should have realised what it was:
 so young, I saw our new life mostly as an 45 a sign of her deep feeling of loss. In one way,
20 adventure, even though I missed my friends I now understand, she was clinging to the way
 and our old home. My parents had important of life that had been taken from her. Mainly,
 work to do, but they had promised to join us though, her refusal to become accustomed to
 as soon as possible. My older brother went living in America was an expression of her
 through a period of anger, saying he hated 50 conviction that our situation was only temporary.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '10 could be so various yet still call themselves tiny apartment we rented apart from spending americans hours keeping it clean this meant that it was i was born in 1942 so i must have been very hot in the summer and freezing in winter about six or seven when the 1948 catastrophe i m sure we could have afforded a fridge but nakba happened as a result thousands of 40 she wouldn t have one preferring to keep 15 palestinian families including mine were things cool in the traditional way forced to leave palestine we spent a short at the time i remember feeling annoyed time in jordan before we children were taken with her stubborn attitude but now looking to america by our aunt and uncle being back i know i should have realised what it was so young i saw our new life mostly as an 45 a sign of her deep feeling of loss in one way 20 adventure even though i missed my friends i now understand she was clinging to the way and our old home my parents had important of life that had been taken from her mainly work to do but they had promised to join us though her refusal to become accustomed to as soon as possible my older brother went living in america was an expression of her through a period of anger saying he hated 50 conviction that our situation was only temporary');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 82, '25 everything about America. My uncle had his ‘Don’t get used to all this,’ she often told us,
 job at the newspaper and was quite fluent in ‘because it won’t last. We’ll be going home soon.’
82 Unit 8');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '25 everything about america my uncle had his don t get used to all this she often told us job at the newspaper and was quite fluent in because it won t last we ll be going home soon 82 unit 8');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 83, 'Period 1 / Reading and comprehension
1 Replace the underlined parts of the sentences with words or phrases from the text.
 (The sentences are in the same order as the words and phrases in the text.)
 1 The reason for her decision is still a hard thing to explain.
 2 She is able to express herself easily in several languages.
 3 I don’t know why you’re being so unwilling to change your mind.
4 He spent two hours holding on tightly to the rock before he was saved.
5 When you live in another country, there are many things you have to get used to.
6 He has a strong belief that what he is doing is the right thing.
2 Answer the questions.
 1 What was the main difference the writer noticed between Palestine and New York?
2 What did she find especially surprising?
3 Why did the family move to another country?
4 How did these people react to the new situation?
 The writer
 Her brother
 Her uncle
5 Why did her aunt refuse to learn English?
6 What did the writer think about her aunt’s attitude at the time?
7 How have the writer’s feelings now changed?
3 Discuss the questions in pairs or small groups.
 1 What are the positive and negative points of living in another country?
 2 Do you think children find it easier or more difficult to get used to new situations than adults? Why?
I think I’d find it quite exciting to live Most children seem to
 in another country, but of course get used to changes
 there are things that I’d miss. quite quickly.
Unit 8 83');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 1 reading and comprehension 1 replace the underlined parts of the sentences with words or phrases from the text the sentences are in the same order as the words and phrases in the text 1 the reason for her decision is still a hard thing to explain 2 she is able to express herself easily in several languages 3 i don t know why you re being so unwilling to change your mind 4 he spent two hours holding on tightly to the rock before he was saved 5 when you live in another country there are many things you have to get used to 6 he has a strong belief that what he is doing is the right thing 2 answer the questions 1 what was the main difference the writer noticed between palestine and new york 2 what did she find especially surprising 3 why did the family move to another country 4 how did these people react to the new situation the writer her brother her uncle 5 why did her aunt refuse to learn english 6 what did the writer think about her aunt s attitude at the time 7 how have the writer s feelings now changed 3 discuss the questions in pairs or small groups 1 what are the positive and negative points of living in another country 2 do you think children find it easier or more difficult to get used to new situations than adults why i think i d find it quite exciting to live most children seem to in another country but of course get used to changes there are things that i d miss quite quickly unit 8 83');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 84, 'Period 2 / Reading and comprehension
1 Look at the pictures and discuss the questions below in pairs or small groups.
 1 What cultures do the pictures make you think of?
 2 What things (e.g. clothes, food) would you choose to show the following?
 ▸ American culture   ▸ African culture   ▸ Palestinian or Arabic culture
kilt
2 Read the text. Then choose the best title. Circle A, B or C.
 A The advantages and disadvantages of living abroad
 B There’s no place like home
 C Culture, language and identity
I enjoyed reading the article ‘Clinging to culture’ and I’d like to add a few points of my own. It’s often been
 observed that expatriates are more likely to show the outward signs of their culture than their fellow
 countrymen who stay at home. Think of Scotsmen in New Zealand who wear kilts, or English people in
 Spain who insist on drinking tea with milk and eating fish and chips, or ‘Irish-Americans’ who often seem
 5 more Irish than the Irish.
As a Welshman living in South America, I can understand why this happens. It’s not that these people spend
 their time looking forward to ‘going home’: they’re usually committed to living in the place they’ve chosen.
 They don’t, for example, object to paying local taxes. They just have a need to hold on to what they see as
 an important part of their identities.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 1 look at the pictures and discuss the questions below in pairs or small groups 1 what cultures do the pictures make you think of 2 what things e g clothes food would you choose to show the following american culture african culture palestinian or arabic culture kilt 2 read the text then choose the best title circle a b or c a the advantages and disadvantages of living abroad b there s no place like home c culture language and identity i enjoyed reading the article clinging to culture and i d like to add a few points of my own it s often been observed that expatriates are more likely to show the outward signs of their culture than their fellow countrymen who stay at home think of scotsmen in new zealand who wear kilts or english people in spain who insist on drinking tea with milk and eating fish and chips or irish americans who often seem 5 more irish than the irish as a welshman living in south america i can understand why this happens it s not that these people spend their time looking forward to going home they re usually committed to living in the place they ve chosen they don t for example object to paying local taxes they just have a need to hold on to what they see as an important part of their identities');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 84, '10 The same kind of need, I believe, happens with language. When I lived in the south of England, one of
 my neighbours was an old lady who had moved there from a northern town when she was quite young.
 Despite living in the south for over fifty years, her accent remained strongly northern. The reason, I think, is
 clear: being ‘a northerner’ was, unconsciously, an essential part of who she was.
Language teachers will tell you that learners often find pronunciation the hardest part of a foreign
 15 language, and I’m sure there’s a connection. If, say, Italian learners of English start speaking with a ‘correct’
 accent, they feel they are becoming more English, and therefore less Italian. Unless you actually want to
 change your identity, it’s hard to let go. Just as an example, listen to French people who speak almost
 perfect English. However good they are, it’s usually impossible to mistake them for anything other than
 French. The accent, it seems, is always the last thing to disappear.
84 Unit 8');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '10 the same kind of need i believe happens with language when i lived in the south of england one of my neighbours was an old lady who had moved there from a northern town when she was quite young despite living in the south for over fifty years her accent remained strongly northern the reason i think is clear being a northerner was unconsciously an essential part of who she was language teachers will tell you that learners often find pronunciation the hardest part of a foreign 15 language and i m sure there s a connection if say italian learners of english start speaking with a correct accent they feel they are becoming more english and therefore less italian unless you actually want to change your identity it s hard to let go just as an example listen to french people who speak almost perfect english however good they are it s usually impossible to mistake them for anything other than french the accent it seems is always the last thing to disappear 84 unit 8');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 85, 'Period 2 / Reading and comprehension
3 Match the words and phrases from the text with their meanings.
WORDS AND PHRASES MEANINGS
 1 expatriates a way of speaking
 2 fellow countrymen b people who live permanently in another country
 3 committed c think or say something is wrong
 4 object d very necessary
 5 unconsciously e those who come from the same country
 6 essential f without thinking about it
 7 accent g completely sure
4 Use the words and phrases in Activity 3 to complete the sentences below.
 1 Others might that it’s too expensive, but I think it’s worth the money.
 2 He never stops trying because he’s fully to the career he’s chosen.
 3 Most at least try to learn the language of their new home.
 4 If you want to study science, it’s to have a good knowledge of maths.
 5 When I’m on holiday, I don’t want to spend all the time with my .
 6 I guessed from your that you are from Australia.
 7 I’ve done this journey so many times that I can find the way .');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 2 reading and comprehension 3 match the words and phrases from the text with their meanings words and phrases meanings 1 expatriates a way of speaking 2 fellow countrymen b people who live permanently in another country 3 committed c think or say something is wrong 4 object d very necessary 5 unconsciously e those who come from the same country 6 essential f without thinking about it 7 accent g completely sure 4 use the words and phrases in activity 3 to complete the sentences below 1 others might that it s too expensive but i think it s worth the money 2 he never stops trying because he s fully to the career he s chosen 3 most at least try to learn the language of their new home 4 if you want to study science it s to have a good knowledge of maths 5 when i m on holiday i don t want to spend all the time with my 6 i guessed from your that you are from australia 7 i ve done this journey so many times that i can find the way');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 85, '5 Choose the best way for the sentences to continue. Circle A, B or C.
 1 The text is probably
 A a letter to an academic journal.    B an article in a magazine.    C a letter to a colleague.
 2 The writer says that the behaviour of many expatriates is
 A hard to explain.   B rather surprising.   C quite well known.
 3 The writer’s neighbour
 A made a decision to speak in a certain way.    C had difficulty in pronouncing some words.
 B had lived in the north for a long time.
 4 The writer believes that
 A no one can ever speak a second language perfectly.
 B it is natural for language learners to keep their foreign accent.
 C English is especially hard to pronounce for French people.
6 Work in pairs. Discuss which opinion
 below you agree with most. ⌘ Pronunciation reminder
 Some words, like object, change their stress
 If you’re learning a language, depending on whether they are used as verbs
 or nouns. For example:
 you should try to pronounce
 it as correctly as possible. They don’t object to paying taxes. (v)
This word is the object of the sentence. (n)
 Even if it was possible, I
 wouldn’t want to speak Other words like this include record, increase
 / decrease, import / export and permit.
 English like a native speaker.
Unit 8 85');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 choose the best way for the sentences to continue circle a b or c 1 the text is probably a a letter to an academic journal b an article in a magazine c a letter to a colleague 2 the writer says that the behaviour of many expatriates is a hard to explain b rather surprising c quite well known 3 the writer s neighbour a made a decision to speak in a certain way c had difficulty in pronouncing some words b had lived in the north for a long time 4 the writer believes that a no one can ever speak a second language perfectly b it is natural for language learners to keep their foreign accent c english is especially hard to pronounce for french people 6 work in pairs discuss which opinion below you agree with most pronunciation reminder some words like object change their stress if you re learning a language depending on whether they are used as verbs or nouns for example you should try to pronounce it as correctly as possible they don t object to paying taxes v this word is the object of the sentence n even if it was possible i wouldn t want to speak other words like this include record increase decrease import export and permit english like a native speaker unit 8 85');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 86, 'Period 3 / Language and vocabulary study
1 Look at the examples. Then answer the questions below.
Examples
 A He wanted to go home. B English people are accustomed to drinking tea with milk.
 She refused to learn any English. They don’t object to paying local taxes.
 Their parents promised to join them as soon They’re not looking forward to going home.
 as possible.
1 Which verb form is are used in the examples in column A?
 2 What kind of word is to in the examples in column B?
 3 What verb form is used after to in the column B examples?
2 Complete the sentences with the correct form of the verbs in brackets: infinitive or -ing form.
 1 The manager decided to spending. (increase)
 2 Don’t worry, I’m quite accustomed to . (wait)
 3 We’ve all agreed to a party next week. (have)
 4 I object to sorry for something I didn’t do. (say)
 5 We are committed to this idea a reality. (make)
 6 People here don’t seem to about their neighbours. (know)
3 Look at the examples. Then answer the questions below.
Examples
 A They used to live in a small village.
 B We were/got used to living in an area where everyone knew everyone else’s business.
In which sentence is
 1 used to a verb to talk about the past?
 2 used an adjective followed by the preposition to, with the same meaning as accustomed to?');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 1 look at the examples then answer the questions below examples a he wanted to go home b english people are accustomed to drinking tea with milk she refused to learn any english they don t object to paying local taxes their parents promised to join them as soon they re not looking forward to going home as possible 1 which verb form is are used in the examples in column a 2 what kind of word is to in the examples in column b 3 what verb form is used after to in the column b examples 2 complete the sentences with the correct form of the verbs in brackets infinitive or ing form 1 the manager decided to spending increase 2 don t worry i m quite accustomed to wait 3 we ve all agreed to a party next week have 4 i object to sorry for something i didn t do say 5 we are committed to this idea a reality make 6 people here don t seem to about their neighbours know 3 look at the examples then answer the questions below examples a they used to live in a small village b we were got used to living in an area where everyone knew everyone else s business in which sentence is 1 used to a verb to talk about the past 2 used an adjective followed by the preposition to with the same meaning as accustomed to');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 86, '4 Complete the sentences with used + to + the correct form of the verbs in brackets.
 1 I think I’ve finally got this kind of food. (eat)
 2 I like a stranger when I first lived here. (feel)
 3 Because he works at night, he’s during the day. (sleep)
 4 She watching films, but now she prefers reading books. (enjoy)
5 Complete the sentences with the prepositions in the box.
 about for of from with on
1 The customer insisted speaking to the manager.
 2 They accused me not telling the truth.
 3 All his parents want to do is prevent him getting hurt.
86 Unit 8');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 complete the sentences with used to the correct form of the verbs in brackets 1 i think i ve finally got this kind of food eat 2 i like a stranger when i first lived here feel 3 because he works at night he s during the day sleep 4 she watching films but now she prefers reading books enjoy 5 complete the sentences with the prepositions in the box about for of from with on 1 the customer insisted speaking to the manager 2 they accused me not telling the truth 3 all his parents want to do is prevent him getting hurt 86 unit 8');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 87, 'Period 3 / Language and vocabulary study
4 She had to be satisfied getting the second prize.
 5 Who is responsible causing all this mess?
 6 She’s very serious wanting to be a doctor.
6 Look at the examples. Then complete the grammar rule by adding the same word
 in both spaces.
Examples Complete the grammar rule
 Apart from being a bit cold, I quite like this place. Certain linking words or phrases that contain a
 (1) (e.g. from) or act like (2) s
 Despite living in the south for over fifty years,
 her accent remained strongly northern. are followed by the -ing form of the verb.
7 Complete the sentences with the -ing form of the verbs in the box.
 have to go have look after save work
1 He is hard to understand because he speaks very quietly, as well as a strong accent.
 2 Despite money for six months, I still can’t afford to buy it.
 3 He’s thinking of getting a job instead of to university.
 4 My mother is becoming ill as a result of such long hours.
 5 What else don’t you like about the job apart from work at weekends?
 6 In addition to the family, she has a part-time job.
Period 4 / Language and vocabulary study
1 Look at the examples. Then answer the questions below.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 3 language and vocabulary study 4 she had to be satisfied getting the second prize 5 who is responsible causing all this mess 6 she s very serious wanting to be a doctor 6 look at the examples then complete the grammar rule by adding the same word in both spaces examples complete the grammar rule apart from being a bit cold i quite like this place certain linking words or phrases that contain a 1 e g from or act like 2 s despite living in the south for over fifty years her accent remained strongly northern are followed by the ing form of the verb 7 complete the sentences with the ing form of the verbs in the box have to go have look after save work 1 he is hard to understand because he speaks very quietly as well as a strong accent 2 despite money for six months i still can t afford to buy it 3 he s thinking of getting a job instead of to university 4 my mother is becoming ill as a result of such long hours 5 what else don t you like about the job apart from work at weekends 6 in addition to the family she has a part time job period 4 language and vocabulary study 1 look at the examples then answer the questions below');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 87, 'Examples
 A A and C are both wrong so the answer must be B. I was born in 1942, so I must have been about six
 or seven at the time.
 B You should realise how lucky you are. I should have realised what it was.
 C The volcano is still active, so it could explode at I’m sure we could have afforded a fridge then.
 any time.
1 What time do all the underlined verbs on the left refer to?
 A the past?   B the present?
 2 What time do all the underlined verbs on the right refer to?
 A the past?   B the present?
 3 Which is the correct construction for ‘past modals’?
 A modal verb + infinitive of have + past participle   B modal verb + present tense of have + past tense
Unit 8 87');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'examples a a and c are both wrong so the answer must be b i was born in 1942 so i must have been about six or seven at the time b you should realise how lucky you are i should have realised what it was c the volcano is still active so it could explode at i m sure we could have afforded a fridge then any time 1 what time do all the underlined verbs on the left refer to a the past b the present 2 what time do all the underlined verbs on the right refer to a the past b the present 3 which is the correct construction for past modals a modal verb infinitive of have past participle b modal verb present tense of have past tense unit 8 87');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 88, 'Period 4 / Language and vocabulary study
4 Which pairs of sentences have the following meanings?
 1 This is my advice.
 It was important to do, but I didn’t do it.
 2 It is a possibility.
 It was possible, but it didn’t happen.
 3 It’s the only logical conclusion left.
 This is a logical conclusion about the past.
2 Match the beginnings of the sentences with the correct endings.
 A (Present modals)
 1 He’s eating it all, so a you should always take water.
 2 You should always ask questions b by entering this competition.
 3 When you go walking in the mountains, c it must be very tasty.
 4 We could win a lot of money d when you don’t understand.
 B (Past modals)
 1 You shouldn’t have blamed him because a he’d been here earlier.
 2 He could have helped if b it could have been an electrical fault.
 3 It’s not in my bag, so c it wasn’t his fault.
 4 We don’t know what caused the fire, but d I must have taken it out.
3 Circle the correct form (present or past).
 1 It is getting late and you look very busy. You must be / must have been exhausted.
 2 We’re not sure yet, but this could be / could have been the solution to our problem.
 3 That car nearly hit you. You should look / should have looked before crossing.
 4 She could win / could have won the race, but she hurt her leg.
 5 He must be / must have been out because he isn’t answering the phone.
 6 The meeting is about to start. Everybody should turn off / should have turned off their mobile phones.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 4 language and vocabulary study 4 which pairs of sentences have the following meanings 1 this is my advice it was important to do but i didn t do it 2 it is a possibility it was possible but it didn t happen 3 it s the only logical conclusion left this is a logical conclusion about the past 2 match the beginnings of the sentences with the correct endings a present modals 1 he s eating it all so a you should always take water 2 you should always ask questions b by entering this competition 3 when you go walking in the mountains c it must be very tasty 4 we could win a lot of money d when you don t understand b past modals 1 you shouldn t have blamed him because a he d been here earlier 2 he could have helped if b it could have been an electrical fault 3 it s not in my bag so c it wasn t his fault 4 we don t know what caused the fire but d i must have taken it out 3 circle the correct form present or past 1 it is getting late and you look very busy you must be must have been exhausted 2 we re not sure yet but this could be could have been the solution to our problem 3 that car nearly hit you you should look should have looked before crossing 4 she could win could have won the race but she hurt her leg 5 he must be must have been out because he isn t answering the phone 6 the meeting is about to start everybody should turn off should have turned off their mobile phones');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 88, '4 Complete the sentences with the past form of the modals in the box + the verbs in brackets.
 must (×2) could should (×2)
1 He realises now that he the offer of a job. (accept)
 2 I can’t find my keys. I them at home. (leave)
 3 There was no need to work late. We the job this morning. (finish)
 4 Everyone is getting worried. Hassan an hour earlier. (arrive)
 5 He is smiling. So he his exams. (pass)
5 Discuss the questions in pairs or small groups.
 1 Is there anything you didn’t do or didn’t know in the past that you now realise was wrong or silly?
 I should have known/realised that …
 2 How old were you when you spoke your first word? What was it?
 I’m not sure but I must have been … It might have been …
 3 Is there anything in your past that you had the chance to do but didn’t?
 When I was …, I could have … but I … instead.
88 Unit 8');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '4 complete the sentences with the past form of the modals in the box the verbs in brackets must 2 could should 2 1 he realises now that he the offer of a job accept 2 i can t find my keys i them at home leave 3 there was no need to work late we the job this morning finish 4 everyone is getting worried hassan an hour earlier arrive 5 he is smiling so he his exams pass 5 discuss the questions in pairs or small groups 1 is there anything you didn t do or didn t know in the past that you now realise was wrong or silly i should have known realised that 2 how old were you when you spoke your first word what was it i m not sure but i must have been it might have been 3 is there anything in your past that you had the chance to do but didn t when i was i could have but i instead 88 unit 8');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 89, 'Period 5 / Integrated skills
1 Discuss the questions in pairs or small groups.
 I remember falling off a chair
 1 What is the earliest thing you remember in your life? and hurting my head. I must
 2 How can you be sure that you really remember it? have been about three.
 Could it be that someone told you later and you
 only think you remember?
 This is such a strange little
 detail that I’m sure I’m the
 only one who remembers it.
2 Listen to the story of someone’s first day
 at school and answer the questions.
 1 How did Laurie Lee get to the school on his first morning?
2 What didn’t he understand during the day?
3 How does he feel when he gets home?
4 He refuses to go again. Why does the speaker find this so believable?
5 What did the teacher mean by ‘sit over there for the present’?
6 What did the young Laurie Lee think the teacher meant?
3 Listen again and check your answers.
4 Work in pairs or small groups. Tell your partner(s) what you remember about
 your own first day at school.
 ▸ How did you feel?
 ▸ What happened during the day?
 ▸ Do you remember anything
 unusual, surprising or funny?
 ▸ Was it a happy or an unhappy
 experience?
I was really looking forward
 to going to school and I
 thought it was exciting.
One of the teachers
 shouted my name and I was
 frightened. I thought I’d done
 something wrong, but I had no
 idea what it could have been!
Unit 8 89');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 1 discuss the questions in pairs or small groups i remember falling off a chair 1 what is the earliest thing you remember in your life and hurting my head i must 2 how can you be sure that you really remember it have been about three could it be that someone told you later and you only think you remember this is such a strange little detail that i m sure i m the only one who remembers it 2 listen to the story of someone s first day at school and answer the questions 1 how did laurie lee get to the school on his first morning 2 what didn t he understand during the day 3 how does he feel when he gets home 4 he refuses to go again why does the speaker find this so believable 5 what did the teacher mean by sit over there for the present 6 what did the young laurie lee think the teacher meant 3 listen again and check your answers 4 work in pairs or small groups tell your partner s what you remember about your own first day at school how did you feel what happened during the day do you remember anything unusual surprising or funny was it a happy or an unhappy experience i was really looking forward to going to school and i thought it was exciting one of the teachers shouted my name and i was frightened i thought i d done something wrong but i had no idea what it could have been unit 8 89');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 90, 'Period 5 / Integrated skills
5 Write a short paragraph about your first day at school or your earliest memory.
 Add details about what happened and how you felt to make the story more believable, and include one or
 two events that aren’t actually true.
6 Work in pairs. Read your paragraphs aloud and try to guess which details are invented.
Period 6 / Writing
1 Complete the story with the linking words and phrases in the box.
during so by as well as that’s why as a result
 but since previously either
We tend to remember experiences that were (1) very good or very bad. Perhaps (2)
 I don’t remember my first holiday, but I definitely do remember my first camping holiday in a tent.
 (3) , we’d always stayed in rented houses, but for some reason my parents decided that camping
 would be fun.
The weather forecast was good, (4) we were looking forward to playing outside in the woods.
 Unfortunately, though, it started raining as soon as we got to the camping place, and it hardly stopped for
 the whole week we were there.
(5) the day, we had to find dry places to pass the time, and usually had to pay to go in.
 (6) , my parents spent more money than they should have done, which annoyed them. What
 annoyed me was having to share a tent with my brother, who turned out to be a very noisy sleeper. If it
 wasn’t him keeping me awake, it was the insects that found their way in. I know camping is supposed to be
 about getting close to nature, (7) I didn’t want to be that close.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 5 integrated skills 5 write a short paragraph about your first day at school or your earliest memory add details about what happened and how you felt to make the story more believable and include one or two events that aren t actually true 6 work in pairs read your paragraphs aloud and try to guess which details are invented period 6 writing 1 complete the story with the linking words and phrases in the box during so by as well as that s why as a result but since previously either we tend to remember experiences that were 1 very good or very bad perhaps 2 i don t remember my first holiday but i definitely do remember my first camping holiday in a tent 3 we d always stayed in rented houses but for some reason my parents decided that camping would be fun the weather forecast was good 4 we were looking forward to playing outside in the woods unfortunately though it started raining as soon as we got to the camping place and it hardly stopped for the whole week we were there 5 the day we had to find dry places to pass the time and usually had to pay to go in 6 my parents spent more money than they should have done which annoyed them what annoyed me was having to share a tent with my brother who turned out to be a very noisy sleeper if it wasn t him keeping me awake it was the insects that found their way in i know camping is supposed to be about getting close to nature 7 i didn t want to be that close');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 90, '(8) the end of the week, we were all glad to go home. It was certainly a memorable holiday,
 (9) being a good lesson for the future: I’ve never gone on another camping holiday
 (10) that first time.
90 Unit 8');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '8 the end of the week we were all glad to go home it was certainly a memorable holiday 9 being a good lesson for the future i ve never gone on another camping holiday 10 that first time 90 unit 8');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 91, 'Period 6 / Writing
2 Write a similar story of a memorable holiday (or other experience) that you had.
 (It could be memorable for good or bad reasons.)
 Use the story in Activity 1 as a model and keep the same paragraph structure.
 Paragraph 1: introduction and background
 Paragraph 2: the beginning of the holiday / experience
 Paragraph 3: the rest of the holiday / experience
 Paragraph 4: conclusion (What do you think about it now?)
In this Unit you have learnt about:
 ▶▶ other cultures
▶▶ verb / adjective + to + -ing structures
▶▶ verb / adjective + other preposition + -ing structures
▶▶ modal verbs with infinitives for present meanings
▶▶ ‘past modal’ verb forms (modal verb + have + past participle)
▶▶ linking words and phrases
▶▶ writing about personal memories
Unit 8 91');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'period 6 writing 2 write a similar story of a memorable holiday or other experience that you had it could be memorable for good or bad reasons use the story in activity 1 as a model and keep the same paragraph structure paragraph 1 introduction and background paragraph 2 the beginning of the holiday experience paragraph 3 the rest of the holiday experience paragraph 4 conclusion what do you think about it now in this unit you have learnt about other cultures verb adjective to ing structures verb adjective other preposition ing structures modal verbs with infinitives for present meanings past modal verb forms modal verb have past participle linking words and phrases writing about personal memories unit 8 91');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 92, 'Letters for Unit 6 Period 5
 This is the normal opening
 Dear Sir / Madam when you are writing to
 someone for the first time and
 I would be grateful if you could send us a list of your products, including don’t know their name. If you
 prices, as we are interested in making a purchase. know the person is male, use
 Dear Sir and if you know the
 I look forward to hearing from you. person is female, use Dear
 Madam.
 Yours faithfully,
C. Andretti This is the ending that goes
 with Dear Sir / Madam.
 Mr Carlo Andretti
 Purchasing Manager
 Kino Machine Tools
Dear Mr Andretti
Thank you for your enquiry. I have pleasure in enclosing a full list of our
 This is the normal opening products, as requested.
 when you know the name
 of the person you are writing If you need any other information, please contact me.
 to. If writing to a woman, use
 Mrs ----- for married women, Yours sincerely,
 Miss ----- for unmarried This is the ending that goes
 with the Dear Mr/Mrs/Miss/
 women or Ms ------ if you R. Allen Ms ------ opening.
 aren’t sure.
 Ralph Allen
 General Manager
 Bestelec Ltd');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'letters for unit 6 period 5 this is the normal opening dear sir madam when you are writing to someone for the first time and i would be grateful if you could send us a list of your products including don t know their name if you prices as we are interested in making a purchase know the person is male use dear sir and if you know the i look forward to hearing from you person is female use dear madam yours faithfully c andretti this is the ending that goes with dear sir madam mr carlo andretti purchasing manager kino machine tools dear mr andretti thank you for your enquiry i have pleasure in enclosing a full list of our this is the normal opening products as requested when you know the name of the person you are writing if you need any other information please contact me to if writing to a woman use mrs for married women yours sincerely miss for unmarried this is the ending that goes with the dear mr mrs miss women or ms if you r allen ms opening aren t sure ralph allen general manager bestelec ltd');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 92, 'Our ref: ES/001
 It is common for companies
 Re: electronic switches enquiry to add a reference number
 (Ref) to their letters below the
 Dear Mr Allen address and date, to help keep
 a record of communications.
 Thank you for the product list you sent recently. We are interested in
 purchasing quite a large number of your electronic switches (item
 reference number 154/056). It is common in business
 letters to show at the top
 Before placing an order, we would need to know if there is a guarantee what the letter is about.
 on these parts, and how long it is. We would also require delivery within Re is the abbreviation that
 introduces this.
 four weeks of placing the order. Could you confirm that this is possible?
We would be grateful if you could send details of methods of payment
 and whether the prices can be reduced for a large order.
Yours sincerely,
C. Andretti
 Mr Carlo Andretti
 Purchasing Manager
 Kino Machine Tools
92');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'our ref es 001 it is common for companies re electronic switches enquiry to add a reference number ref to their letters below the dear mr allen address and date to help keep a record of communications thank you for the product list you sent recently we are interested in purchasing quite a large number of your electronic switches item reference number 154 056 it is common in business letters to show at the top before placing an order we would need to know if there is a guarantee what the letter is about on these parts and how long it is we would also require delivery within re is the abbreviation that introduces this four weeks of placing the order could you confirm that this is possible we would be grateful if you could send details of methods of payment and whether the prices can be reduced for a large order yours sincerely c andretti mr carlo andretti purchasing manager kino machine tools 92');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 93, 'Wordlist
Note: the words from each unit are in alphabetical mention (verb)
order, not the order that they appear in the unit. misunderstanding (noun)
 pat (verb)
Unit 1
be / get used to (verb) put (someone) up (phrasal verb)
confident (adjective) reluctant (adjective)
creative (adjective) run into (phrasal verb)
excuse (noun) straight (adverb = immediately)
factor (noun) stranger (noun)
field (noun = area of interest) the latter (pronoun phrase)
foundation course (noun phrase) turn out (phrasal verb)
like-minded (adjective)
on show (adjective phrase) Unit 4
optional (adjective) addicted (to) (adjective)
participate (in) (verb) border (noun)
potential (noun) capable (adjective)
routine (noun) citizen (noun)
set (noun) fear (noun)
stuck (adjective) hub (noun)
zone (noun) justified (adjective)
 motivated (adjective)
 network (noun)
Unit 2
aware (of) (adjective) panic (noun)
convinced (adjective) potential (adjective)
disappointed (adjective) questionnaire (noun)
fees (noun) remote (adjective)
inevitable (adjective) restrictions (noun)
nowadays (adverb) shrink (verb)
persevere (verb) trend (noun)
patient / impatient (adjectives) vary (verb)
personal (adjective)
point (noun = purpose) Unit 5
priority (noun) charity (noun / adjective)
revise (verb) / revision (noun) co-ordinated (adjective)
reward (verb / noun) controversial (adjective)
 employment (noun)
 fantasy (noun)
Unit 3
bald (adjective) job security (noun phrase)
catch up (with someone) (phrasal verb) make a living (verb phrase)
coincidence (noun) neglect (verb)
colleague (noun) outweigh (verb)
come across (phrasal verb) prospects (noun)
error (noun) reveal (verb)
(un)intended (adjective) stage fright (noun phrase)
keep in touch (verb phrase) throughout (preposition)
knowledge (noun) worth (adjective)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'wordlist note the words from each unit are in alphabetical mention verb order not the order that they appear in the unit misunderstanding noun pat verb unit 1 be get used to verb put someone up phrasal verb confident adjective reluctant adjective creative adjective run into phrasal verb excuse noun straight adverb immediately factor noun stranger noun field noun area of interest the latter pronoun phrase foundation course noun phrase turn out phrasal verb like minded adjective on show adjective phrase unit 4 optional adjective addicted to adjective participate in verb border noun potential noun capable adjective routine noun citizen noun set noun fear noun stuck adjective hub noun zone noun justified adjective motivated adjective network noun unit 2 aware of adjective panic noun convinced adjective potential adjective disappointed adjective questionnaire noun fees noun remote adjective inevitable adjective restrictions noun nowadays adverb shrink verb persevere verb trend noun patient impatient adjectives vary verb personal adjective point noun purpose unit 5 priority noun charity noun adjective revise verb revision noun co ordinated adjective reward verb noun controversial adjective employment noun fantasy noun unit 3 bald adjective job security noun phrase catch up with someone phrasal verb make a living verb phrase coincidence noun neglect verb colleague noun outweigh verb come across phrasal verb prospects noun error noun reveal verb un intended adjective stage fright noun phrase keep in touch verb phrase throughout preposition knowledge noun worth adjective');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 94, 'Wordlist
puzzle (noun)
 Unit 6 stubborn (adjective)
 attempt (noun) unconsciously (adverb)
 breakthrough (noun)
 currently (adverb)
 distribute (verb)
 graphic (adjective)
 humanitarian (adjective)
 lack (noun)
 marketing (noun)
 market share (noun phrase)
 market value (noun phrase)
 returns (noun = profit)
 run (verb = manage)
 sector (noun)
 upmarket (adjective)
Unit 7
 amateur (adjective / noun)
 astonishing (adjective)
 combination (noun)
 criteria (noun – plural)
 drop (verb = leave out)
 get on (with) (phrasal verb)
 infuriated (adjective)
 judge (verb)
 objective (adjective)
 promising (adjective)
 reserve (noun / adjective)
 rule out (phrasal verb)
 terror (noun)
 tragedy (noun)
 trial (noun / adjective)
Unit 8
 accent (noun)
 accustomed (adjective)
 cling (onto) (verb)
 committed (adjective)
 conviction (noun)
 essential (adjective)
 expatriate (noun)
 fellow countrymen (noun phrase)
 fluent (adjective)
 object (to) (verb)
94');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'wordlist puzzle noun unit 6 stubborn adjective attempt noun unconsciously adverb breakthrough noun currently adverb distribute verb graphic adjective humanitarian adjective lack noun marketing noun market share noun phrase market value noun phrase returns noun profit run verb manage sector noun upmarket adjective unit 7 amateur adjective noun astonishing adjective combination noun criteria noun plural drop verb leave out get on with phrasal verb infuriated adjective judge verb objective adjective promising adjective reserve noun adjective rule out phrasal verb terror noun tragedy noun trial noun adjective unit 8 accent noun accustomed adjective cling onto verb committed adjective conviction noun essential adjective expatriate noun fellow countrymen noun phrase fluent adjective object to verb 94');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 95, 'Grammar reference
Unit 1 Present perfect simple or continuous?
Present tenses 1 We use the present perfect simple tense to talk
 about recent past experiences that are important
1 We use the present simple tense to talk about
 at the time of speaking.
 regular or repeated actions, especially with
 I’ve joined the Palestine Society.
 ‘frequency adverbs’ like often or usually.
 People often get stuck in their comfort zones. 2 We also use this tense to talk about general past
 experience when it doesn’t matter when the
2 We also use this tense for general truths that don’t
 experience happened (the important thing is the
 change, and for some verbs that describe states
 experience itself).
 rather than actions, for example seem or like.
 I’ve joined two other clubs and have participated
 Clubs and societies are a vital part of college life.
 in three events so far.
 It seems as if everyone is speaking a different
 language. 3 We use the present perfect continuous tense to
 talk about actions that began in the past and have
3 We use the present continuous tense to describe
 continued up to the present.
 actions that are in progress at or around the time
 I’ve been studying English for five years.
 of speaking, or to talk about continuous change
 that isn’t finished yet. 4 We use the same tense to focus on the (unfinished)
 My brother is speaking on the phone at the activity itself and emphasise that the action has
 moment. been in progress throughout the period.
 Mahmoud’s English is getting better quickly. She’s under stress because she’s been studying
 so much.
4 Many verbs (sometimes called ‘stative’ verbs)
 can’t usually be used in a continuous tense
 because they describe states, not actions. Unit 2
 Examples include: Infinitives and -ing forms
 like, love, hate, prefer, etc., want, seem, know,
 1 We use the infinitive form (with to) after certain
 believe, remember, suppose, agree, mean, realise,
 verbs like advise, want, ask and tell.
 recognise, understand.
 Many people think they can’t change their lives. 2 When an object is needed, it goes between the
 Please be quiet. I’m thinking. verb and the infinitive.
 Experts advise us to break this habit.
5 Some state verbs can be used in both tenses, but
 with a different meaning, according to whether or 3 We also use the infinitive form to talk about
 not the verb is an action, for example think, have purpose (the reason why you do something).
 and look. You need good exam results to go to university.
 He looks worried. 4 We use the -ing form after certain verbs like enjoy
 What are you looking at? and like.
 Not many students enjoy revising for exams.
Present perfect (general)
 5 We always use the -ing form after prepositions
1 We make the present perfect (simple) tense with like in and by.
 have + the past participle of the main verb. He likes playing football, but he’s not interested in
2 We make the present perfect (continuous) tense watching it on TV.
 with have + the past participle of the verb be + the 6 Some verbs change their meaning when they are
 -ing form of the main verb. followed by the infinitive or -ing forms.
3 Sentences in the present perfect tense tell He was getting tired, so he stopped working.
 us more about the present than the past. For (simply stopping the action you are doing)
 example, the meanings of the two sentences We were lost, so we stopped to ask the way.
 below are more or less the same. (stopping one action in order to do another)
 I’ve also joined two other clubs. Remember to eat regularly and healthily.
 I’m also a member of two other clubs. (actions we have to do or should do)
 I remember feeling stressed when I was doing
 school exams.
 (remembering actions / situations that happened
 in the past)');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'grammar reference unit 1 present perfect simple or continuous present tenses 1 we use the present perfect simple tense to talk about recent past experiences that are important 1 we use the present simple tense to talk about at the time of speaking regular or repeated actions especially with i ve joined the palestine society frequency adverbs like often or usually people often get stuck in their comfort zones 2 we also use this tense to talk about general past experience when it doesn t matter when the 2 we also use this tense for general truths that don t experience happened the important thing is the change and for some verbs that describe states experience itself rather than actions for example seem or like i ve joined two other clubs and have participated clubs and societies are a vital part of college life in three events so far it seems as if everyone is speaking a different language 3 we use the present perfect continuous tense to talk about actions that began in the past and have 3 we use the present continuous tense to describe continued up to the present actions that are in progress at or around the time i ve been studying english for five years of speaking or to talk about continuous change that isn t finished yet 4 we use the same tense to focus on the unfinished my brother is speaking on the phone at the activity itself and emphasise that the action has moment been in progress throughout the period mahmoud s english is getting better quickly she s under stress because she s been studying so much 4 many verbs sometimes called stative verbs can t usually be used in a continuous tense because they describe states not actions unit 2 examples include infinitives and ing forms like love hate prefer etc want seem know 1 we use the infinitive form with to after certain believe remember suppose agree mean realise verbs like advise want ask and tell recognise understand many people think they can t change their lives 2 when an object is needed it goes between the please be quiet i m thinking verb and the infinitive experts advise us to break this habit 5 some state verbs can be used in both tenses but with a different meaning according to whether or 3 we also use the infinitive form to talk about not the verb is an action for example think have purpose the reason why you do something and look you need good exam results to go to university he looks worried 4 we use the ing form after certain verbs like enjoy what are you looking at and like not many students enjoy revising for exams present perfect general 5 we always use the ing form after prepositions 1 we make the present perfect simple tense with like in and by have the past participle of the main verb he likes playing football but he s not interested in 2 we make the present perfect continuous tense watching it on tv with have the past participle of the verb be the 6 some verbs change their meaning when they are ing form of the main verb followed by the infinitive or ing forms 3 sentences in the present perfect tense tell he was getting tired so he stopped working us more about the present than the past for simply stopping the action you are doing example the meanings of the two sentences we were lost so we stopped to ask the way below are more or less the same stopping one action in order to do another i ve also joined two other clubs remember to eat regularly and healthily i m also a member of two other clubs actions we have to do or should do i remember feeling stressed when i was doing school exams remembering actions situations that happened in the past');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 96, '5 We make will less certain by adding the word
 Unit 3
 probably.
 Past tenses I’m not sure yet but I’ll probably catch the 9.30
 1 We can use past tenses together, especially in train.
 stories, to talk about how actions are related. Future statements using will
 Last night, I arrived at the hotel quite late and
 We can use will in different ways to talk about the
 went straight to bed.
 future.
 (past simple + past simple: two completed actions
 Researchers predict that the figures will continue to
 in the past)
 rise in future. (confidently predicting or expecting that
 I was talking to an old school friend when she
 something is certain)
 mentioned another person called Jan.
 The next flight to arrive will be the 732 from London.
 (past continuous + past simple: one action
 (giving new information to the public / announcing)
 happened while another action was in progress)
 There’s nothing on TV so I think I’ll go to bed. (talking
 Some guests had left when Samir arrived.
 about something you’ve just decided)
 (past perfect + past simple: one action was
 Don’t worry. I’ll help you solve the problem. (making
 completed before another action happened)
 an offer)
 2 In more complicated sentences, we can use all
 three past tenses. The past simple tense does Other ways of talking about the future
 the main job of telling the story, and the other two 1 We use the present continuous tense to talk about
 give background information. things that are definitely arranged.
 I’m having a party next Saturday.
 (past simple)
 (past perfect) 2 We use going to (do) when we have some
 evidence to make us certain about the future,
 (past continuous)
 or to talk about things that we intend or have
 decided to do (but are not necessarily completely
 One day I noticed that the bananas I had bought arranged).
 about a week before were going brown. That wall doesn’t look safe. It’s going to fall over
 I was talking to an old school friend that I’d kept in one day.
 touch with when she mentioned another person. He says he’s going to do his homework.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '5 we make will less certain by adding the word unit 3 probably past tenses i m not sure yet but i ll probably catch the 9 30 1 we can use past tenses together especially in train stories to talk about how actions are related future statements using will last night i arrived at the hotel quite late and we can use will in different ways to talk about the went straight to bed future past simple past simple two completed actions researchers predict that the figures will continue to in the past rise in future confidently predicting or expecting that i was talking to an old school friend when she something is certain mentioned another person called jan the next flight to arrive will be the 732 from london past continuous past simple one action giving new information to the public announcing happened while another action was in progress there s nothing on tv so i think i ll go to bed talking some guests had left when samir arrived about something you ve just decided past perfect past simple one action was don t worry i ll help you solve the problem making completed before another action happened an offer 2 in more complicated sentences we can use all three past tenses the past simple tense does other ways of talking about the future the main job of telling the story and the other two 1 we use the present continuous tense to talk about give background information things that are definitely arranged i m having a party next saturday past simple past perfect 2 we use going to do when we have some evidence to make us certain about the future past continuous or to talk about things that we intend or have decided to do but are not necessarily completely one day i noticed that the bananas i had bought arranged about a week before were going brown that wall doesn t look safe it s going to fall over i was talking to an old school friend that i d kept in one day touch with when she mentioned another person he says he s going to do his homework');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 96, 'Unit 4 Unit 5
 Modal verbs of probability Direct and indirect questions
 1 We use the modal verbs might, may and could to 1 In direct questions, the subject comes after the
 say that something is possible. verb.
 Young Palestinians are starting small technology 2 Questions beginning with a question word like
 companies that could / might / may help the when or why ask for information.
 Palestinian economy. What subjects are you studying?
 We can’t make any plans yet because he might / may
 3 Questions without a question word ask for a yes
 not come.
 or no answer.
 2 We use will / won’t as a modal verb when we are Have you enjoyed working for a charity?
 certain about a future event.
 4 When we report questions, the subject comes
 The one thing we can predict is that the figures
 before the verb, as in normal sentences.
 will continue to rise in future.
 I asked him what subject she was studying.
 We won’t be in time now. It’s too late.
 5 Changes like moving tenses into the past and
 3 When we make negative statements about
 changing pronouns are the same as in normal
 possibility, we can’t use couldn’t. This is because
 reported speech.
 couldn’t has another meaning (wasn’t able to).
 6 When reporting questions without question
 4 We can make could, might or may more certain
 words, we use either if or whether.
 by adding the word well.
 They asked him if / whether he had enjoyed
 He has all the right qualifications, so he could /
 working for a charity.
 might / may well get the job.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'unit 4 unit 5 modal verbs of probability direct and indirect questions 1 we use the modal verbs might may and could to 1 in direct questions the subject comes after the say that something is possible verb young palestinians are starting small technology 2 questions beginning with a question word like companies that could might may help the when or why ask for information palestinian economy what subjects are you studying we can t make any plans yet because he might may 3 questions without a question word ask for a yes not come or no answer 2 we use will won t as a modal verb when we are have you enjoyed working for a charity certain about a future event 4 when we report questions the subject comes the one thing we can predict is that the figures before the verb as in normal sentences will continue to rise in future i asked him what subject she was studying we won t be in time now it s too late 5 changes like moving tenses into the past and 3 when we make negative statements about changing pronouns are the same as in normal possibility we can t use couldn t this is because reported speech couldn t has another meaning wasn t able to 6 when reporting questions without question 4 we can make could might or may more certain words we use either if or whether by adding the word well they asked him if whether he had enjoyed he has all the right qualifications so he could working for a charity might may well get the job');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 97, '7 We don’t use question marks with reported Causative structures
 questions. 1 We make ‘causative’ structures (to have / get
Negative questions something done) with the verbs have or get,
 followed by an object and a past participle.
We can use negative questions to show doubt, anger
 If it’s a physical product, you’ll need to find a way
or surprise.
 to have it made for you.
Isn’t it a long way to walk? (I’m not sure I can manage
that.) 2 We use the structure to talk about actions we
Didn’t you ask for his phone number? (If not, how can don’t do ourselves, but ask / tell / pay someone
we call him back?) else to do for us.
Haven’t you finished yet? (You’ve been doing it a long Have the figures checked by someone who
time.) understands money.
 He learnt a lot about how to get his products
Question tags noticed.
1 When the main sentence is positive, the tag is
 usually negative; when the main sentence is Unit 7
 negative, the tag is usually positive.
 It’s quite cold today, isn’t it? Past mistakes and regrets
 You’ve made a mistake, haven’t you? 1 To talk about things we did wrong in the past, we
2 When the main verb is be, an auxiliary verb can use the verb wish + the past perfect tense.
 (e.g. have) or a modal verb (e.g. should), we repeat I wish I’d listened to the manager’s advice.
 this in the tag. I wish we hadn’t been so over-confident.
 I shouldn’t really do this, should I? 2 We can use the verb regret + the -ing form to
3 With all other verbs, we use the verb do / don’t or express the same idea.
 did / didn’t in the tag. They regret paying so much for the player.
 Nowadays, we know differently, don’t we? 3 To make negative sentences with regret, we put
 the word not before the -ing form.
Unit 6 He regrets not working harder at school.
 4 To criticise someone’s (or your own) past actions
Reporting advice and orders
 or decisions, we use should (not) + the infinitive
1 We use the verb tell to report orders / instructions form of the verb have + the past participle of the
 and warn to report negative advice. main verb (should / shouldn’t have done).
2 Tell, advise and warn are all followed by an object The referee made two mistakes: he should have
 and the infinitive form of the verb (with to). sent the City captain off in the first half, but he
3 When we use the word not, we put it between the shouldn’t have sent the United defender off in the
 object and the infinitive. second half.
4 After all three verbs, we can use that + a clause
 with a verb in a past tense. Unit 8
5 After advise and warn, we can use against + the Verbs and prepositions
 -ing form of the verb. 1 Some verbs are always followed by the same
 ‘We think you should spend more on marketing.’ preposition.
 They told / advised me to spend more on Some English people insist on drinking tea with milk.
 marketing.
 2 After the preposition, we use the -ing form of the
 ‘You shouldn’t spend all your money.’
 verb.
 A lot of people told / advised / warned him not to
 We were used to living in an area where everyone
 spend all his money.
 knew everyone else’s business.
 ‘Don’t forget that business start-ups are really
 They don’t object to paying local taxes.
 hard work.’
 They’re not looking forward to going home.
 A friend told / advised / warned me that business
 start-ups were really hard work. 3 Certain linking words or phrases also contain a
 ‘Don’t put all your profits into developing new ideas.’ preposition or act like prepositions. These are
 Someone advised / warned me against putting all followed by the -ing form of the verb.
 my profits into developing new ideas Apart from being a bit cold, I quite like this place.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), '7 we don t use question marks with reported causative structures questions 1 we make causative structures to have get negative questions something done with the verbs have or get followed by an object and a past participle we can use negative questions to show doubt anger if it s a physical product you ll need to find a way or surprise to have it made for you isn t it a long way to walk i m not sure i can manage that 2 we use the structure to talk about actions we didn t you ask for his phone number if not how can don t do ourselves but ask tell pay someone we call him back else to do for us haven t you finished yet you ve been doing it a long have the figures checked by someone who time understands money he learnt a lot about how to get his products question tags noticed 1 when the main sentence is positive the tag is usually negative when the main sentence is unit 7 negative the tag is usually positive it s quite cold today isn t it past mistakes and regrets you ve made a mistake haven t you 1 to talk about things we did wrong in the past we 2 when the main verb is be an auxiliary verb can use the verb wish the past perfect tense e g have or a modal verb e g should we repeat i wish i d listened to the manager s advice this in the tag i wish we hadn t been so over confident i shouldn t really do this should i 2 we can use the verb regret the ing form to 3 with all other verbs we use the verb do don t or express the same idea did didn t in the tag they regret paying so much for the player nowadays we know differently don t we 3 to make negative sentences with regret we put the word not before the ing form unit 6 he regrets not working harder at school 4 to criticise someone s or your own past actions reporting advice and orders or decisions we use should not the infinitive 1 we use the verb tell to report orders instructions form of the verb have the past participle of the and warn to report negative advice main verb should shouldn t have done 2 tell advise and warn are all followed by an object the referee made two mistakes he should have and the infinitive form of the verb with to sent the city captain off in the first half but he 3 when we use the word not we put it between the shouldn t have sent the united defender off in the object and the infinitive second half 4 after all three verbs we can use that a clause with a verb in a past tense unit 8 5 after advise and warn we can use against the verbs and prepositions ing form of the verb 1 some verbs are always followed by the same we think you should spend more on marketing preposition they told advised me to spend more on some english people insist on drinking tea with milk marketing 2 after the preposition we use the ing form of the you shouldn t spend all your money verb a lot of people told advised warned him not to we were used to living in an area where everyone spend all his money knew everyone else s business don t forget that business start ups are really they don t object to paying local taxes hard work they re not looking forward to going home a friend told advised warned me that business start ups were really hard work 3 certain linking words or phrases also contain a don t put all your profits into developing new ideas preposition or act like prepositions these are someone advised warned me against putting all followed by the ing form of the verb my profits into developing new ideas apart from being a bit cold i quite like this place');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 98, 'Grammar reference
Despite living in the south for over fifty years, her
 accent remained strongly northern.
 Past forms of modal verbs
 1 We make modal verbs refer to the past by adding
 have + the past participle of the main verb.
 I was born in 1942, so I must have been about six
 or seven at the time. (This is a logical conclusion
 about the past)
 2 Apart from referring to the past, the modal verbs
 keep their normal meanings.
 I’m sure we could have afforded a fridge at the
 time. (It was possible but it didn’t happen.)
 I should have realised what it was. (It was
 important to do but I didn’t do it.)
98');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'grammar reference despite living in the south for over fifty years her accent remained strongly northern past forms of modal verbs 1 we make modal verbs refer to the past by adding have the past participle of the main verb i was born in 1942 so i must have been about six or seven at the time this is a logical conclusion about the past 2 apart from referring to the past the modal verbs keep their normal meanings i m sure we could have afforded a fridge at the time it was possible but it didn t happen i should have realised what it was it was important to do but i didn t do it 98');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 99, 'Writing samples
Applications and personal statements
Sometimes there is a section of an application form (for a job or a course) which asks you to write
something about yourself. The example below shows a typical way of completing a section like this.
Pay attention to the underlined tenses and verb forms.
Please explain in about 200 words your reasons for choosing this course, your experience in the
 field and how you expect your interest in the subject to develop.
I am applying for this course because I have been interested in the subject of the
 environment for many years, and I would like to work in this field as a career in the future.
 I have been reading books about environmental science since I was twelve years old, so I
 know quite a lot about the basic ideas, but I need to extend what I already know.
At the moment, I am studying biology, geography and English as my main subjects at
 school, and I believe these subjects will all be useful in the career I have chosen. Since
 I started secondary school, I have been a member of the school Environment Society,
 and have been President of the society for the last two years.
After finishing my final exams in June, I plan to spend a year doing this course, and I
 will then apply to university to study Environmental Science. My general aim is to
 study climate change and especially its impact on wildlife. I believe this is one of the
 most important problems that we face in the 21st century.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples applications and personal statements sometimes there is a section of an application form for a job or a course which asks you to write something about yourself the example below shows a typical way of completing a section like this pay attention to the underlined tenses and verb forms please explain in about 200 words your reasons for choosing this course your experience in the field and how you expect your interest in the subject to develop i am applying for this course because i have been interested in the subject of the environment for many years and i would like to work in this field as a career in the future i have been reading books about environmental science since i was twelve years old so i know quite a lot about the basic ideas but i need to extend what i already know at the moment i am studying biology geography and english as my main subjects at school and i believe these subjects will all be useful in the career i have chosen since i started secondary school i have been a member of the school environment society and have been president of the society for the last two years after finishing my final exams in june i plan to spend a year doing this course and i will then apply to university to study environmental science my general aim is to study climate change and especially its impact on wildlife i believe this is one of the most important problems that we face in the 21st century');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 99, 'I hope my application is successful, and I am looking forward to studying at your college.
Sometimes colleges or universities ask for a separate personal statement. The following table gives advice about
writing personal statements.
DO … DON’T …
 say why you are applying (and why for this course in make general statements (e.g. ‘I have always been
 particular) interested in Economics.’)
 explain what makes you suitable (e.g. the skills you have) make unsupported claims (e.g. ‘I am a very determined
 give examples of things you’ve done outside education person.’)
 (but only if they show something about you) mention negative points or make excuses for things you
 say what your future aims are (if you’re not sure, just say haven’t done
 what you hope to gain from the course) use famous quotations (they want to know what you
 make yourself stand out from other applicants think, not someone else)
 check your spelling and grammar (and get someone try to be funny (it usually doesn’t work)
 else to look at it too) use underlining, bold type, etc. for emphasis
 plan your statement and do plenty of research copy from online examples (universities have ways of
 make sure you keep under the word limit (if there is one) checking this)
 leave it till the last minute
99');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'i hope my application is successful and i am looking forward to studying at your college sometimes colleges or universities ask for a separate personal statement the following table gives advice about writing personal statements do don t say why you are applying and why for this course in make general statements e g i have always been particular interested in economics explain what makes you suitable e g the skills you have make unsupported claims e g i am a very determined give examples of things you ve done outside education person but only if they show something about you mention negative points or make excuses for things you say what your future aims are if you re not sure just say haven t done what you hope to gain from the course use famous quotations they want to know what you make yourself stand out from other applicants think not someone else check your spelling and grammar and get someone try to be funny it usually doesn t work else to look at it too use underlining bold type etc for emphasis plan your statement and do plenty of research copy from online examples universities have ways of make sure you keep under the word limit if there is one checking this leave it till the last minute 99');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 100, 'Writing samples
Below is a sample plan for a personal statement, explaining what information to include and how to arrange it.
PERSONAL STATEMENT PLAN
 Paragraph 1: Why you are applying
 Give your reasons for choosing the course.
 Say why the subject interests you.
 Explain how your interest developed.
 Mention your ambitions for the future.
 Paragraph 2: What you have done
 Mention subjects you are studying (connected with the course).
 Describe any extra reading you’ve done around the subject.
 Give examples of activities (in and outside school) that show your interest.
 (These could include visits, talks, work experience, volunteering.)
 Paragraph 3: Why you are suitable for the course
 Give evidence that you are the right person.
 Mention skills that you have that will help you during the course.
 (These can include non-academic skills like teamwork or time management.)
 Say how your studies and extra activities developed these skills.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples below is a sample plan for a personal statement explaining what information to include and how to arrange it personal statement plan paragraph 1 why you are applying give your reasons for choosing the course say why the subject interests you explain how your interest developed mention your ambitions for the future paragraph 2 what you have done mention subjects you are studying connected with the course describe any extra reading you ve done around the subject give examples of activities in and outside school that show your interest these could include visits talks work experience volunteering paragraph 3 why you are suitable for the course give evidence that you are the right person mention skills that you have that will help you during the course these can include non academic skills like teamwork or time management say how your studies and extra activities developed these skills');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 100, 'Discussion essays
 There are several types of essay titles that ask you to discuss something. The most common ones are:
 • comparing (e.g. What are the main differences between x and y?)
 • for and against / advantages and disadvantages
 • agreeing or disagreeing (e.g. Some people think ... How far do you agree?)
 • opinion (e.g. What do think about …?)
 These are quite similar, but it is important to read the question carefully and make sure you understand what you
 need to do. It is then useful to write a plan in which you organise your ideas into paragraphs. The example below
 covers the first three types of essays above.
Paragraph 1: Introduction
 Background to the question (What does it mean? Why is it important?)
 Statement of aims (What are you going to discuss?)
Paragraph 2: Advantages / arguments for / reasons for agreeing (examples)
Paragraph 3: Disadvantages / arguments against / reasons for disagreeing
Paragraph 4: Conclusion
 Summary of arguments
 Own opinion
The fourth type of essay, asking for your opinion of an idea, statement or quotation, can be a little more difficult to
 organise. Below is an example of a plan for a particular essay question.
Title: How are technological ways of written communication different from letters, and which purposes or situations
 are better for different methods?
100');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'discussion essays there are several types of essay titles that ask you to discuss something the most common ones are comparing e g what are the main differences between x and y for and against advantages and disadvantages agreeing or disagreeing e g some people think how far do you agree opinion e g what do think about these are quite similar but it is important to read the question carefully and make sure you understand what you need to do it is then useful to write a plan in which you organise your ideas into paragraphs the example below covers the first three types of essays above paragraph 1 introduction background to the question what does it mean why is it important statement of aims what are you going to discuss paragraph 2 advantages arguments for reasons for agreeing examples paragraph 3 disadvantages arguments against reasons for disagreeing paragraph 4 conclusion summary of arguments own opinion the fourth type of essay asking for your opinion of an idea statement or quotation can be a little more difficult to organise below is an example of a plan for a particular essay question title how are technological ways of written communication different from letters and which purposes or situations are better for different methods 100');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 101, 'Writing samples
Paragraph 1: Introduction
 Letters becoming less popular / replaced by technological communication methods
 (examples)
Paragraph 2: general advantages of modern communication methods
Paragraph 3: advantages / disadvantages of social media, Twitter, etc. for communication
Paragraph 4: purposes/situations where letters are more suitable
Paragraph 5: Conclusion
 Different types of writing suit different purposes and situations, so people will probably
 continue to write letters, even if less than before.
Formal letters
We write formal letters to people that we don’t know or have never met, for example covering letters and letters
asking for information. Below is an example of a short general enquiry/covering letter in a formal style. Note the
underlined sentences and phrases, which are useful in most kinds of formal letter.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples paragraph 1 introduction letters becoming less popular replaced by technological communication methods examples paragraph 2 general advantages of modern communication methods paragraph 3 advantages disadvantages of social media twitter etc for communication paragraph 4 purposes situations where letters are more suitable paragraph 5 conclusion different types of writing suit different purposes and situations so people will probably continue to write letters even if less than before formal letters we write formal letters to people that we don t know or have never met for example covering letters and letters asking for information below is an example of a short general enquiry covering letter in a formal style note the underlined sentences and phrases which are useful in most kinds of formal letter');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 101, 'This is the normal opening when
 you are writing to someone for
 the first time and don’t know
 their name. If you know the
 Dear Sir / Madam
 person is male, use Dear Sir
 and if you know the person is
 I am writing to enquire about possible vacancies with you company.
 female, use Dear Madam.
 I am currently looking for employment as I am due to leave school
 at the end of June. I have good language and IT skills, which I hope
 The simplest and most common
 would make me suitable for various jobs.
 way to begin a formal letter is to
 give your reason for writing.
 I enclose my CV, and I would be grateful if you could keep it on file in
 case of any future opportunities.
If you need any further information, please contact me.
Thank you very much for your help, and I look forward to hearing
 from you.
Yours faithfully, This is the ending that goes with
 Dear Sir / Madam.
101');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'this is the normal opening when you are writing to someone for the first time and don t know their name if you know the dear sir madam person is male use dear sir and if you know the person is i am writing to enquire about possible vacancies with you company female use dear madam i am currently looking for employment as i am due to leave school at the end of june i have good language and it skills which i hope the simplest and most common would make me suitable for various jobs way to begin a formal letter is to give your reason for writing i enclose my cv and i would be grateful if you could keep it on file in case of any future opportunities if you need any further information please contact me thank you very much for your help and i look forward to hearing from you yours faithfully this is the ending that goes with dear sir madam 101');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 102, 'Writing samples
Business letters
 The style of business letters is mostly the same as other formal letters. It is important to keep to the main point /
 purpose, but remain polite (without being too personal). Below are two examples of business letters.
This is the normal opening
 when you know the name
 Dear Mr Andretti of the person you are writing to.
 If writing to a woman, use Mrs
 Thank you for your enquiry. I have pleasure in enclosing a full list of our ----- for married women, Miss
 products, as requested. ----- for unmarried women or
 Ms ------ if you aren’t sure.
 If you need any other information, please contact me.
Yours sincerely, This is the ending that goes with
 the Dear Mr/Mrs/Miss/
 R. Allen Ms ------ opening.
Ralph Allen
 General Manager
 Bestelec Ltd
It is common for companies to
 add a reference number (Ref) to
 Our ref: ES/001 their letters below the address
 and date, to help keep a record
 Re: electronic switches enquiry of communications.
 Dear Mr Allen
Thank you for the product list you sent recently. We are interested in
 purchasing quite a large number of your electronic switches (item
 reference number 154/056). It is common in business letters
 to show at the top what the letter
 Before placing an order, we would need to know if there is a guarantee is about. Re is the abbreviation
 on these parts, and how long it is. We would also require delivery within that introduces this.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples business letters the style of business letters is mostly the same as other formal letters it is important to keep to the main point purpose but remain polite without being too personal below are two examples of business letters this is the normal opening when you know the name dear mr andretti of the person you are writing to if writing to a woman use mrs thank you for your enquiry i have pleasure in enclosing a full list of our for married women miss products as requested for unmarried women or ms if you aren t sure if you need any other information please contact me yours sincerely this is the ending that goes with the dear mr mrs miss r allen ms opening ralph allen general manager bestelec ltd it is common for companies to add a reference number ref to our ref es 001 their letters below the address and date to help keep a record re electronic switches enquiry of communications dear mr allen thank you for the product list you sent recently we are interested in purchasing quite a large number of your electronic switches item reference number 154 056 it is common in business letters to show at the top what the letter before placing an order we would need to know if there is a guarantee is about re is the abbreviation on these parts and how long it is we would also require delivery within that introduces this');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 102, 'four weeks of placing the order. Could you confirm that this is possible?
We would be grateful if you could send details of methods of payment
 and whether the prices can be reduced for a large order.
Yours sincerely,
C. Andretti
 Mr Carlo Andretti
 Purchasing Manager
 Kino Machine Tools
102');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'four weeks of placing the order could you confirm that this is possible we would be grateful if you could send details of methods of payment and whether the prices can be reduced for a large order yours sincerely c andretti mr carlo andretti purchasing manager kino machine tools 102');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 103, 'Writing samples
Summaries
You may sometimes be asked to write a summary of a longer text. First, read through the text and underline or
highlight the main ideas, and decide what you can take out without losing the main message. This will usually
include:
• examples
• information repeated in different words
• extra comments and opinions
The example below shows examples of what you can take out from a text.
Well, not everyone is the same of course. [Some students, for example, say they revise better while
 listening to music, but others find it distracts their attention.] So the first thing to do is to think
 about what’s best for you. [Ask yourself questions like: Do I work better early in the morning or in
 evening? Alone or with another person? That kind of thing.]
[So, as I say, there may not be one method that fits all students.] There are, however, certain pieces
 of advice that seem to work for most people. Firstly, make a timetable so that you can see how
 much time you need to give to each subject. [I know it may seem obvious, but it definitely works.]
 And of course once you’ve got your timetable, you have to keep to it, otherwise there’s no point in
 having it.
Second, try to revise in the same place all the time. [It could be your own room or the library or
 somewhere else.] After a short time you’ll probably find that it’s easier to start working because
 you’re in your ‘work space’.');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'writing samples summaries you may sometimes be asked to write a summary of a longer text first read through the text and underline or highlight the main ideas and decide what you can take out without losing the main message this will usually include examples information repeated in different words extra comments and opinions the example below shows examples of what you can take out from a text well not everyone is the same of course some students for example say they revise better while listening to music but others find it distracts their attention so the first thing to do is to think about what s best for you ask yourself questions like do i work better early in the morning or in evening alone or with another person that kind of thing so as i say there may not be one method that fits all students there are however certain pieces of advice that seem to work for most people firstly make a timetable so that you can see how much time you need to give to each subject i know it may seem obvious but it definitely works and of course once you ve got your timetable you have to keep to it otherwise there s no point in having it second try to revise in the same place all the time it could be your own room or the library or somewhere else after a short time you ll probably find that it s easier to start working because you re in your work space');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 103, 'Apart from the ‘where and when’ questions, there’s the question of the best method to use – [in
 other words, the ‘how’. As I said, different ways work better for different people, but] one thing
 that always seems to give good results is summarising your notes using diagrams and highlighting
 the main ideas. [Use coloured pens for different things – a red pen for examples, blue for reasons,
 and so on.]
Finally, don’t work for too long at one time, especially on the same subject. Take short breaks from
 time to time to give your brain a rest. Go somewhere else and do something different. [Oh, there’s
 one more thing I forgot to mention, but it’s very important.] Make sure you get enough sleep.
 Nobody works at their best when they’re tired.
Finally, read through what is left and make sure it still makes logical sense. If necessary, rewrite some sentences
in a shorter way and add any linking words or phrases that you might need to make the meaning clear.
103');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'apart from the where and when questions there s the question of the best method to use in other words the how as i said different ways work better for different people but one thing that always seems to give good results is summarising your notes using diagrams and highlighting the main ideas use coloured pens for different things a red pen for examples blue for reasons and so on finally don t work for too long at one time especially on the same subject take short breaks from time to time to give your brain a rest go somewhere else and do something different oh there s one more thing i forgot to mention but it s very important make sure you get enough sleep nobody works at their best when they re tired finally read through what is left and make sure it still makes logical sense if necessary rewrite some sentences in a shorter way and add any linking words or phrases that you might need to make the meaning clear 103');
INSERT INTO chunks (book_id, page, text) VALUES ('english-12-pb', 104, 'Macmillan Education 2015 p104(tr), Alamy/Hero Images Inc. p58(bl), Alamy/
4 Crinan Street Image Source pp58(tl), 92, 95, Alamy/Terry Mathews
London N1 9XW p104(tl), Alamy/George Munday p114(tr), Alamy Stock
A division of Springer Nature Limited Photo/CORDON PRESS p88(Bale), Alamy/Pixsooz p45,
 Alamy Stock Photo/Laszlo Szirtesi p88(Ronaldo), Alamy/
Companies and representatives throughout the world Valeriy Novikov p60(tl), Alamy Stock Photo/xMarshall
Pupil’s Book 12 p105(bm);
 Corbis/Somos Images/Steve Hix p92;
ISBN 978-0-230-41587-4 BananaStock/Punchstock p122(tr);
 Brand X p119;
Text, design and illustration © Springer Nature Limited 2015 Getty Images pp112, 124; Getty Images/AFP/AHMAD
Written by Steve Baxter AL-RUBAYE p40, Getty Images/Blend Images p102(cl),
 Getty Images/Bob Thomas Sports Photography p88(br),
The author has asserted their right to be identified as the Getty Images/Peter Dazeley p11, Getty Images/Hero Images
author of this work in accordance with the Copyright, pp68(tl, br), 90(tr), Getty Images/iStockphoto p48, Getty
Designs and Patents Act 1988. Images/Photodisc p5, Getty Images/David Sacks p17, Alamy
 Stock Photo/Sport In Pictures p90(tl);
First published 2015 iStockphoto p111;
This edition published 2018 Macmillan Publishers Ltd/ Paul Bricknell p50;
First edition entitled English for Palestine Pupil’s Book 12 OJO Images p21;
published 2015 by Springer Nature Limited PhotoDisc/Getty Images p90(br);
 Rex Features p4, Rex Features/Image Broker p105(br);
All rights reserved. No part of this publication may be Thinkstock/Getty Images/iStockphoto pp6, 55, 60(tm, tr),
reproduced, stored in a retrieval system, or transmitted 68(bl), 76, 90(tm, bm), 102(br), 114(tl), 122(bl), Thinkstock/
in any form or by any means, electronic, mechanical, Getty Images/Moodboard RF pp90(bl), 102(tr), Thinkstock/
photocopying, recording, or otherwise, without the prior Jurisam p105(bl).
written permission of the publishers.
 These materials may contain links for third party websites.
Original design by Melissa Orrom Swan We have no control over, and are not responsible for, the
Page make-up by J&D Glover Ltd contents of such third party websites. Please use care when
Illustrated by Ilias Arahovitis, Judy Brown, Jorge Santillan accessing them.
Cover design by Macmillan Publishers Limited 2011 The inclusion of any specific companies, commercial
Cover photograph by Norbert Sipos products, trade names or otherwise does not constitute
Picture research by Emily Taylor and Sarah Wells or imply its endorsement or recommendation by Springer
 Nature Limited.
 Any views expressed in this publication are those of the
The author and publishers would like to thank the following State of Palestine and represented by the Publisher on behalf
for permission to reproduce their photographs: of the State of Palestine.
ArabianEye p8; Printed and bound in Palestine
Alamy Stock Photo/Action Plus Sports Images p88(Messi),
Alamy/Sarah Ahrens p109, Alamy/Corbis/Super RF
p114(tm), Alamy/Cultura Creative p68(tr), Alamy/Heritage
Image Partnership Ltd © ADAGP, Paris and DACS, London');
INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), 'macmillan education 2015 p104 tr alamy hero images inc p58 bl alamy 4 crinan street image source pp58 tl 92 95 alamy terry mathews london n1 9xw p104 tl alamy george munday p114 tr alamy stock a division of springer nature limited photo cordon press p88 bale alamy pixsooz p45 alamy stock photo laszlo szirtesi p88 ronaldo alamy companies and representatives throughout the world valeriy novikov p60 tl alamy stock photo xmarshall pupil s book 12 p105 bm corbis somos images steve hix p92 isbn 978 0 230 41587 4 bananastock punchstock p122 tr brand x p119 text design and illustration springer nature limited 2015 getty images pp112 124 getty images afp ahmad written by steve baxter al rubaye p40 getty images blend images p102 cl getty images bob thomas sports photography p88 br the author has asserted their right to be identified as the getty images peter dazeley p11 getty images hero images author of this work in accordance with the copyright pp68 tl br 90 tr getty images istockphoto p48 getty designs and patents act 1988 images photodisc p5 getty images david sacks p17 alamy stock photo sport in pictures p90 tl first published 2015 istockphoto p111 this edition published 2018 macmillan publishers ltd paul bricknell p50 first edition entitled english for palestine pupil s book 12 ojo images p21 published 2015 by springer nature limited photodisc getty images p90 br rex features p4 rex features image broker p105 br all rights reserved no part of this publication may be thinkstock getty images istockphoto pp6 55 60 tm tr reproduced stored in a retrieval system or transmitted 68 bl 76 90 tm bm 102 br 114 tl 122 bl thinkstock in any form or by any means electronic mechanical getty images moodboard rf pp90 bl 102 tr thinkstock photocopying recording or otherwise without the prior jurisam p105 bl written permission of the publishers these materials may contain links for third party websites original design by melissa orrom swan we have no control over and are not responsible for the page make up by j d glover ltd contents of such third party websites please use care when illustrated by ilias arahovitis judy brown jorge santillan accessing them cover design by macmillan publishers limited 2011 the inclusion of any specific companies commercial cover photograph by norbert sipos products trade names or otherwise does not constitute picture research by emily taylor and sarah wells or imply its endorsement or recommendation by springer nature limited any views expressed in this publication are those of the the author and publishers would like to thank the following state of palestine and represented by the publisher on behalf for permission to reproduce their photographs of the state of palestine arabianeye p8 printed and bound in palestine alamy stock photo action plus sports images p88 messi alamy sarah ahrens p109 alamy corbis super rf p114 tm alamy cultura creative p68 tr alamy heritage image partnership ltd adagp paris and dacs london');
