# Project 6 · 자동차 보험료 계산 (GLM)

1977년 스웨덴 자동차보험 자료와 1956년 캐나다 자동차보험 자료를 이용해
**사고 빈도(frequency)와 사고 심도(severity)를 각각 GLM으로 모형화**하고,
두 모형을 결합해 운전자·차량 그룹별로 **차등화된 보험료를 산출**한 뒤
이를 계산해 주는 Shiny 애플리케이션을 개발했습니다.

> 이론통계학 2 · 5인 팀 프로젝트 (2025-2학기)

## 분석 내용

| 파트 | 내용 | 파일 |
|---|---|---|
| Part 1 | **사고 빈도 모형** — 주행거리 · 지역 · 무사고 등급 · 차종을 설명변수로 Poisson GLM(offset = log 가입자 수), Binomial GLM, 음이항 GLM 적합. Stepwise(AIC/BIC) 변수 선택, Pearson · Deviance 잔차 진단, 과대산포 검토, 단순 추정치와 GLM 추정치의 안정성 비교 | [`Part1.Rmd`](Part1.Rmd) |
| Part 2 | **사고 심도 모형** — 건당 지급보험금에 Gamma GLM(log link) 적합, 잔차 진단, 사고 건수가 적은 그룹에서 GLM 추정의 장점 검토 | [`Part2.Rmd`](Part2.Rmd) |
| Part 3 | **보험료 산출 및 손해율** — 빈도 × 심도 모형으로 수준조합별 순보험료 공식 제시, 그룹별 · 전체 손해율 계산, 단순계산 보험료와 GLM 보험료 비교, 캐나다 자료 적용 | [`Part3.Rmd`](Part3.Rmd) |
| App | 무사고 등급 · 주행거리 · 지역 · 차종 · 자기부담금 · 보상한도를 입력하면 예상 보험료와 등급별/주행거리별 보험료 변화를 보여주는 계산기 | [`app/app.R`](app/app.R) |

## 실행 방법

1. 이 폴더에 `data/` 폴더를 만들고 데이터 파일을 넣습니다. (데이터는 저장소에 포함되어 있지 않습니다.)
   - `data/1977-스웨덴자동차 보험_1956-캐나다자동차보험자료.xlsx` — Part 1, 2
   - `data/data.xls` — Part 3
2. Part 1, 2, 3은 각각 독립적으로 실행됩니다. Part 3는 파일 안에서 빈도 모형(`model1`, Poisson GLM)과 심도 모형(`model2`, Gamma GLM)을 적합한 뒤 보험료와 손해율을 계산합니다.

## Shiny App

🔗 **https://siyeonkim.shinyapps.io/carinsurance/**

![Car insurance premium app](images/app.jpg)
