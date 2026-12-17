# fsQCA 실행 스크립트 v8 (2026-12-17) — 투고 논문 (가)용
# v7(38건, 조건 LOCAL)에서 바뀐 점:
#  - 모집단: IEA 구상·타당성 69건과 해상풍력 미표기 사업을 1차 자료와 대조해 2026-06-30 이전 중단이 확인된 7건
#    (HyNetherlands 1, H2ermes, Herne Bay, Flotta, Salamander, OX2 Neptunus, Power2X Pärnu)을 편입 → 본 분석 45건.
#    Yara Sluiskil(Haddock)은 네덜란드 IPCEI 평가보고서(2026-04) "Gestopt"에 따라 취소(0), SUPPORT 1(IPCEI 선정).
#  - 조건: LOCAL(현지 수요) 대신 INTEGRATION(생산·소비의 물리적 통합: 같은 부지·가동 중 배관 1 / 배관 FID·건설 중 0.67 /
#    배관 계획(FID 전)·트럭 0.33 / 선박·연결 없음 0)을 본 모형에 사용. 구척도 LOCAL과 대안 보정 SUPPORT_opex(자본 0.67 / 자본+운영 1)는
#    단계별 분석 A1~A5에서 비교.
#  - exclude_candidate: 0 본 분석 / 1 모집단 제외(Måde 등) / 2 강건성 전용(RVO 해상 실증 1·2) / 3 확인 대기(Nordsee Two 수전해)
#  - 증빙 상태 열 ev_OFFTAKE, ev_SUPPORT, ev_INTEGRATION (A 1차 자료 / B 문헌·보도 / C 미확인) → 강건성 (v)(w)
# 결과 변수 OUT: 가동 1 / FID·건설 0.9 / 실증 0.4 / 보류 0.4 / 휴면 0.3 / 취소 0 (OUT_v6: 실증 0.6)
# 실행: fsqca_input_v8.csv가 있는 폴더에서  Rscript fsqca_run_v8.R > /dev/null   (result_v8.txt에 기록)
# 설치(처음 한 번): install.packages("QCA")
library(QCA)

sink("result_v8.txt", split = TRUE)
cat("fsqca_run_v8 — 실행일:", format(Sys.Date()), " QCA 버전:", as.character(packageVersion("QCA")), "\n")

try(invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8")), silent = TRUE)
d0 <- read.csv("fsqca_input_v8.csv", encoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE)
names(d0)[1] <- sub("^\ufeff", "", names(d0)[1])
conds  <- c("PORT","GRID","OFFTAKE","INTEGRATION","SMALL","SUPPORT")     # 본 모형(A3)
condsL <- c("PORT","GRID","OFFTAKE","LOCAL","SMALL","SUPPORT")           # 구척도 LOCAL
d0$NOUT <- 1 - d0$OUT
d   <- subset(d0, exclude_candidate == 0)                                # 본 분석 45건
d38 <- subset(d, id <= 47)                                               # 종전 모집단 38건(Yara 정정 반영)
cat("\nN(본 분석) =", nrow(d), " (종전 모집단 38건 + 신규 편입", nrow(d) - nrow(d38), "건)\n")
print(table(d$status)); print(table(d$country))

# 공통 함수 ---------------------------------------------------------------
run_out <- function(dat, cs, n_cut = 2, incl = 0.75, label = "") {
  tt <- truthTable(dat, outcome = "OUT", conditions = cs, incl.cut = incl, n.cut = n_cut,
                   pri.cut = 0.5, show.cases = TRUE, sort.by = "OUT, n")
  cat("\n=== ", label, " | OUT truth table (incl.cut ", incl, ", n.cut ", n_cut, ") ===\n", sep = ""); print(tt)
  cat("\n--- ", label, " | conservative ---\n", sep = "");  print(try(minimize(tt, details = TRUE)))
  cat("\n--- ", label, " | parsimonious ---\n", sep = "");  print(try(minimize(tt, include = "?", details = TRUE)))
  cat("\n--- ", label, " | intermediate (dir.exp = 1) ---\n", sep = "")
  print(try(minimize(tt, include = "?", details = TRUE, dir.exp = setNames(rep(1, length(cs)), cs))))
  invisible(tt)
}
run_nout <- function(dat, cs, n_cut = 2, incl = 0.75, label = "") {
  tt <- truthTable(dat, outcome = "NOUT", conditions = cs, incl.cut = incl, n.cut = n_cut,
                   pri.cut = 0.5, show.cases = TRUE, sort.by = "OUT, n")
  cat("\n=== ", label, " | NOUT truth table ===\n", sep = ""); print(tt)
  cat("\n--- ", label, " | NOUT conservative ---\n", sep = "");  print(try(minimize(tt, details = TRUE)))
  cat("\n--- ", label, " | NOUT parsimonious ---\n", sep = ""); print(try(minimize(tt, include = "?", details = TRUE)))
  cat("\n--- ", label, " | NOUT intermediate (dir.exp = 0) ---\n", sep = "")
  print(try(minimize(tt, include = "?", details = TRUE, dir.exp = setNames(rep(0, length(cs)), cs))))
  invisible(tt)
}
run_both <- function(dat, cs, label, n_cut = 2, incl = 0.75) { run_out(dat, cs, n_cut, incl, label); run_nout(dat, cs, n_cut, incl, label) }

# 1. 본 분석: 필요조건 ----------------------------------------------------
cat("\n\n######## 1. 본 분석(45건, INTEGRATION, SUPPORT) ########\n")
cat("\n[1-1] 성립(OUT)의 필요조건\n");  print(pof(d[, conds], outcome = "OUT",  data = d, relation = "necessity"))
cat("\n[1-2] 중단(NOUT)의 필요조건\n"); print(pof(d[, conds], outcome = "NOUT", data = d, relation = "necessity"))
nc <- 1 - d[, conds]; names(nc) <- paste0("n", conds)
cat("\n[1-3] 조건 부정의 중단 필요조건\n"); print(pof(nc, outcome = "NOUT", data = d, relation = "necessity"))

# 2. 본 분석: 진리표와 세 가지 해 (성립), 중단의 해 ------------------------
tt_main <- run_out(d,  conds, 2, 0.75, "[2] MAIN 45 cases (A3)")
tt_nout <- run_nout(d, conds, 2, 0.75, "[3] MAIN 45 cases (A3)")

# 3. 핵심 조합 적합도(표 4-3·그림 4-1용)
cat("\n[4] 핵심 조합 적합도\n")
print(pof("GRID*~OFFTAKE",                                outcome = "NOUT", data = d, relation = "sufficiency"))
print(pof("~PORT*~OFFTAKE*~INTEGRATION*~SUPPORT",          outcome = "NOUT", data = d, relation = "sufficiency"))
print(pof("GRID*~OFFTAKE + ~PORT*~OFFTAKE*~INTEGRATION*~SUPPORT", outcome = "NOUT", data = d, relation = "sufficiency"))
print(pof("PORT*GRID*OFFTAKE*INTEGRATION*SMALL*SUPPORT",   outcome = "OUT",  data = d, relation = "sufficiency"))   # 종전 '핵심 행'
print(pof("OFFTAKE*SMALL*SUPPORT",                         outcome = "OUT",  data = d, relation = "sufficiency"))   # v7 핵심 조합(참고)

# 4. 단계별 분석 A1·A2·A4·A5 (A3 = 본 분석) ------------------------------
cat("\n\n######## 4. 단계별 분석(표본·조건 변경을 하나씩 적용) ########\n")
run_both(d38, condsL, "A1: 38 cases, LOCAL, SUPPORT (Yara corrected)")
run_both(d,   condsL, "A2: 45 cases, LOCAL, SUPPORT")
dS <- d; dS$SUPPORT <- dS$SUPPORT_opex
run_both(dS,  condsL, "A4: 45 cases, LOCAL, SUPPORT_opex")
run_both(dS,  conds,  "A5: 45 cases, INTEGRATION, SUPPORT_opex")

# 5. 강건성 ---------------------------------------------------------------
cat("\n\n######## 5. 강건성 ########\n")
# (a) 결과 보정 비교: 실증 0.6(v6 값)
d_v6 <- d; d_v6$OUT <- d_v6$OUT_v6; d_v6$NOUT <- 1 - d_v6$OUT
run_both(d_v6, conds, "(a) DEMO 0.6 (v6 coding)")
# (b) 다단계 사업 통합: GET H2 1·2·3, Lingen 1·2, Gigastack I·II, Aghada 2·3을 각 1건으로
d_ph <- subset(d, phase_keep == 1)
cat("\n(b) phase-collapsed N =", nrow(d_ph), "\n")
run_both(d_ph, conds, "(b) phase-collapsed")
run_out(d_ph, conds, 1, 0.75, "(b) phase-collapsed, n.cut 1")
# (c) 조건 하나씩 제외
for (drop1 in conds) { cs <- setdiff(conds, drop1); run_both(d, cs, paste0("(c) drop ", drop1)) }
# (d) 일관성 기준 0.80 / 0.85
for (ic in c(0.80, 0.85)) run_both(d, conds, paste0("(d) incl.cut ", ic), 2, ic)
# (e) 행당 최소 사례 수 1
run_both(d, conds, "(e) n.cut 1", 1, 0.75)
# (f) 휴면·보류 제외(취소·성립만)
d_strict <- subset(d, !(status %in% c("Dormant","On hold")))
cat("\n(f) strict N =", nrow(d_strict), "\n")
run_both(d_strict, conds, "(f) dormant/on hold excluded, n.cut 2")
run_out(d_strict, conds, 1, 0.75, "(f) dormant/on hold excluded, n.cut 1")
# (g) 모집단 제외 후보까지 모두 포함(플래그 1·2·3 포함)
d_all <- d0; cat("\n(g) all records N =", nrow(d_all), "\n")
run_both(d_all, conds, "(g) all records incl. excluded candidates")
# (h) 공적 지원 보정값: 국가·지방정부 보조 0.55 -> 0.67, 1
for (v in c(0.67, 1)) { d_s <- d; d_s$SUPPORT[abs(d_s$SUPPORT - 0.55) < 1e-6] <- v; run_both(d_s, conds, paste0("(h) SUPPORT 0.55 -> ", v)) }
# (i) 규모 경계 1GW: 200MW~1GW(0.33)를 0.67로
d_1gw <- d; d_1gw$SMALL[abs(d_1gw$SMALL - 0.33) < 1e-6] <- 0.67
run_both(d_1gw, conds, "(i) SMALL boundary 1GW")
# (j) 실증 사업 제외
d_nodemo <- subset(d, status != "DEMO"); cat("\n(j) no-DEMO N =", nrow(d_nodemo), "\n")
run_both(d_nodemo, conds, "(j) DEMO excluded")
# (k) 수전해 위치(ONSHORE)를 일곱째 조건으로 추가
run_both(d, c(conds, "ONSHORE"), "(k) 7 conditions incl. ONSHORE")
# (l) 용량 미발표 3건(Green Fuels Hamburg, RWE–ArcelorMittal, Dogger Bank)의 SMALL 1 -> 0.67, -> 0.33, 제외
sel_unk <- grepl("Green Fuels|RWE-Arcelor|Dogger Bank", d$case)
cat("\n(l) unknown-capacity cases:", d$case[sel_unk], "\n")
for (v in c(0.67, 0.33)) { d_unk <- d; d_unk$SMALL[sel_unk] <- v; run_both(d_unk, conds, paste0("(l) unknown-capacity SMALL ", v)) }
run_both(d[!sel_unk, ], conds, "(l) unknown-capacity cases excluded")
# (m) Måde 1·2단계 포함(IEA 분류대로)
d_made <- subset(d0, exclude_candidate == 0 | grepl("European Energy", case)); cat("\n(m) Made included N =", nrow(d_made), "\n")
run_both(d_made, conds, "(m) Made included")
# (n)(o)(p) 결과 보정 민감도: 연구·시험 목적 설비를 실증(0.4)으로
d_h2m <- d; d_h2m$OUT[grepl("H2Mare", d_h2m$case)] <- 0.4; d_h2m$NOUT <- 1 - d_h2m$OUT
run_both(d_h2m, conds, "(n) H2Mare scored 0.4")
d_lin <- d; d_lin$OUT[grepl("Pilotanlage Lingen", d_lin$case)] <- 0.4; d_lin$NOUT <- 1 - d_lin$OUT
run_both(d_lin, conds, "(o) Lingen pilot 1-2 scored 0.4")
d_both <- d_lin; d_both$OUT[grepl("H2Mare", d_both$case)] <- 0.4; d_both$NOUT <- 1 - d_both$OUT
run_both(d_both, conds, "(p) H2Mare and Lingen pilot scored 0.4")
# (q) 사업 단위 통합(단계 용량 합산)
small_of <- function(mw) ifelse(mw >= 1000, 0, ifelse(mw >= 200, 0.33, ifelse(mw >= 50, 0.67, 1)))
d_pj <- subset(d, phase_keep == 1); caps <- c(GETH2 = 300, LINGEN = 14, GIGASTACK = 1000, AGHADA = 1000)
for (g in names(caps)) { idx <- d_pj$project_group == g; if (any(idx)) d_pj$SMALL[idx] <- small_of(caps[g]) }
d_pj$NOUT <- 1 - d_pj$OUT; cat("\n(q) project-level merge N =", nrow(d_pj), "\n")
run_both(d_pj, conds, "(q) project-level merge, summed capacity")
# (r) IEA 원본 상태 적용: 사업자 자료로 IEA와 다르게 코딩한 Offshore-to-X(휴면 0.3)를 IEA대로 취소(0)
d_iea <- d; d_iea$OUT[d_iea$id == 26] <- 0; d_iea$NOUT <- 1 - d_iea$OUT
run_both(d_iea, conds, "(r) IEA status for Offshore-to-X")
# (s) Lingen 1단계(IEA 전력 유형 Grid+Renewables) 제외
d_nl1 <- subset(d, id != 18); cat("\n(s) Lingen phase 1 excluded N =", nrow(d_nl1), "\n")
run_both(d_nl1, conds, "(s) Lingen phase 1 excluded")
# (t) 정부 주도 해상 실증 구상(RVO 1·2) 포함 — 분석 단위 검정 (2026-12-17 추가)
d_rvo <- subset(d0, exclude_candidate %in% c(0, 2)); cat("\n(t) RVO demos included N =", nrow(d_rvo), "\n")
run_both(d_rvo, conds, "(t) RVO offshore demos included")
# (u) Nordsee Two 수전해(검토자 인용 문서 확인 대기) 포함
d_n2 <- subset(d0, exclude_candidate %in% c(0, 3)); cat("\n(u) Nordsee Two included N =", nrow(d_n2), "\n")
run_both(d_n2, conds, "(u) Nordsee Two electrolyser included")
# (v) 미확인(C) 조건값을 교차점 아래(0.45)와 위(0.55)로 대체 — 공개 자료 부재와 조건 부재의 구분 (QCA는 정확히 0.5를 허용하지 않음)
cat("\n(v) unconfirmed conditions: OFFTAKE", sum(d$ev_OFFTAKE == "C"), " SUPPORT", sum(d$ev_SUPPORT == "C"), " INTEGRATION", sum(d$ev_INTEGRATION == "C"), "\n")
for (v in c(0.45, 0.55)) {
  d_c <- d
  d_c$OFFTAKE[d_c$ev_OFFTAKE == "C"] <- v; d_c$SUPPORT[d_c$ev_SUPPORT == "C"] <- v; d_c$INTEGRATION[d_c$ev_INTEGRATION == "C"] <- v
  run_both(d_c, conds, paste0("(v) unconfirmed conditions set to ", v))
}
# (w) 미확인 조건이 둘 이상인 사례 제외
n_c <- (d$ev_OFFTAKE == "C") + (d$ev_SUPPORT == "C") + (d$ev_INTEGRATION == "C")
d_w <- d[n_c < 2, ]; cat("\n(w) cases with >=2 unconfirmed conditions excluded:", d$case[n_c >= 2], " N =", nrow(d_w), "\n")
run_both(d_w, conds, "(w) >=2 unconfirmed excluded")
# (x) 신규 편입 사례의 결과 보정 민감도: Flotta 휴면 0.3, Pärnu 취소 0
d_x <- d; d_x$OUT[d_x$id == 51] <- 0.3; d_x$OUT[d_x$id == 54] <- 0; d_x$NOUT <- 1 - d_x$OUT
run_both(d_x, conds, "(x) Flotta 0.3, Parnu 0")
# (y) INTEGRATION 척도 민감도: 트럭 운송 0.67 / 계획 배관 0.67
d_y1 <- d; d_y1$INTEGRATION[d_y1$id %in% c(20, 31, 50)] <- 0.67
run_both(d_y1, conds, "(y1) truck delivery scored 0.67")
d_y2 <- d; d_y2$INTEGRATION[abs(d_y2$INTEGRATION - 0.33) < 1e-6 & !(d_y2$id %in% c(20, 31, 50))] <- 0.67
run_both(d_y2, conds, "(y2) planned pipeline scored 0.67")
# (z) 신규 편입 7건 중 경계 사례(Pärnu, Salamander) 제외
d_z <- subset(d, !(id %in% c(52, 54))); cat("\n(z) Parnu and Salamander excluded N =", nrow(d_z), "\n")
run_both(d_z, conds, "(z) Parnu and Salamander excluded")

# 6. 그림 4-1 자료: 중단 해의 소속값 대 중단 소속값 --------------------------
d$SOL_NOUT <- pmax(pmin(d$GRID, 1 - d$OFFTAKE), pmin(1 - d$PORT, 1 - d$OFFTAKE, 1 - d$INTEGRATION, 1 - d$SUPPORT))
d$CORE_OUT <- pmin(d$PORT, d$GRID, d$OFFTAKE, d$INTEGRATION, d$SMALL, d$SUPPORT)
pdf("xyplot_nout_v8.pdf", width = 6, height = 6)
try(XYplot(d$SOL_NOUT, d$NOUT, relation = "sufficiency", xlab = "GRID*~OFFTAKE + ~PORT*~OFFTAKE*~INTEGRATION*~SUPPORT", ylab = "NOUT"))
dev.off()
png("xyplot_nout_v8.png", width = 1500, height = 1500, res = 250)
try(XYplot(d$SOL_NOUT, d$NOUT, relation = "sufficiency", xlab = "GRID*~OFFTAKE + ~PORT*~OFFTAKE*~INTEGRATION*~SUPPORT", ylab = "NOUT"))
dev.off()
write.csv(d[, c("id","case","status", conds, "OUT","NOUT","SOL_NOUT","CORE_OUT")], "xyplot_nout_v8_data.csv", row.names = FALSE)

sink()
cat("\n완료: result_v8.txt, xyplot_nout_v8.pdf/png, xyplot_nout_v8_data.csv 확인\n")
