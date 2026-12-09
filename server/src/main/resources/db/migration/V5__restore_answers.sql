-- 가이드 중심 전환을 되돌린다. 코드는 연습 문제만 있던 때로 돌아갔다.
--
-- V2~V4 는 이미 운영과 개발 DB 에 적용돼 있어 파일을 지울 수 없다. 지우면
-- Flyway 가 "적용됐는데 코드에 없는 마이그레이션" 으로 기동을 막는다. 그래서
-- 그대로 두고, 되돌린 코드가 다시 읽는 것만 여기서 되살린다.
--
-- V2 가 지운 셋을 V1 과 같은 정의로 다시 만든다. 지운 reports·hidden_answers 의
-- 행은 돌아오지 않는다 — 신고와 숨김은 처음부터 다시 쌓인다.
--
-- V3 의 가이드 테이블과 V4 의 origin 칸은 남긴다. 읽는 곳이 없을 뿐 해가 없고,
-- 가이드 작업을 다시 꺼낼 때 그대로 쓸 수 있다.

create view question_stats as
    select question_id,
           count(*)                        as total,
           count(*) filter (where partial) as partial,
           count(*) filter (where exact)   as exact
      from submissions
  group by question_id;

create table reports (
    id          bigint generated always as identity primary key,
    question_id text        not null references questions (id),
    name        text        not null,
    created_at  timestamptz not null default now()
);

create index reports_created_idx on reports (created_at desc);

create table hidden_answers (
    question_id text        not null references questions (id),
    name        text        not null,
    created_at  timestamptz not null default now(),
    primary key (question_id, name)
);
