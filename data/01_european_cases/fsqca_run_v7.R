# fsQCA 실행 스크립트 v7 (2026-12-13; 2026-12-16 (l) 추가, HOPE 국가 BEL) — 투고 논문 (가)용
# v6과 같은 40건·6개 조건. 결과 변수를 '상업 규모의 성립'으로 정의해
# 실증 사업(status == DEMO) 3건의 OUT을 0.6 -> 0.4로 재보정했다(fsqca_input_v7.csv의 OUT; v6 값은 OUT_v6).
# 본 분석과 강건성 점검을 한 스크립트에서 모두 실행하고 result_v7.txt에 기록한다.
# 실행: fsqca_input_v7.csv가 있는 폴더에서  Rscript fsqca_run_v7.R
# 설치(처음 한 번): install.packages("QCA")
library(QCA)

sink("result_v7.txt", split = TRUE)
cat("fsqca_run_v7 — 실행일:", format(Sys.Date()), " QCA 버전:", as.character(packageVersion("QCA")), "\n")

try(invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8")), silent = TRUE)
d0 <- read.csv("fsqca_input_v7.csv", encoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE)
names(d0)[1] <- sub("^﻿", "", names(d0)[1])
conds <- c("PORT","GRID","OFFTAKE","LOCAL","SMALL","SUPPORT")
d0 <- d0[, c("id","case","country","status","exclude_candidate","project_group","phase_keep", conds, "ONSHORE", "OUT","OUT_v6")]
d47 <- d0
d   <- subset(d0, exclude_candidate == 0)          # 본 분석 40건
d$NOUT <- 1 - d$OUT; d47$NOUT <- 1 - d47$OUT
cat("\nN(본 분석) =", nrow(d), "  실증 재보정 건수:", sum(d$status == "DEMO"), "\n")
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
  cat("\n--- ", label, " | NOUT parsimonious ---\n", sep = ""); print(try(minimize(tt, include = "?", details = TRUE)))
  cat("\n--- ", label, " | NOUT intermediate (dir.exp = 0) ---\n", sep = "")
  print(try(minimize(tt, include = "?", details = TRUE, dir.exp = setNames(rep(0, length(cs)), cs))))
  invisible(tt)
}

# 1. 본 분석: 필요조건 ----------------------------------------------------
cat("\n\n######## 1. 본 분석(40건, 실증 0.4) ########\n")
cat("\n[1-1] 성립(OUT)의 필요조건\n");  print(pof(d[, conds], outcome = "OUT",  data = d, relation = "necessity"))
cat("\n[1-2] 중단(NOUT)의 필요조건\n"); print(pof(d[, conds], outcome = "NOUT", data = d, relation = "necessity"))
nc <- 1 - d[, conds]; names(nc) <- paste0("n", conds)
cat("\n[1-3] 조건 부정의 중단 필요조건\n"); print(pof(nc, outcome = "NOUT", data = d, relation = "necessity"))

# 2. 본 분석: 진리표와 세 가지 해, 중단의 해 --------------------------------
tt_main <- run_out(d, conds, 2, 0.75, "[2] MAIN 40 cases, DEMO 0.4")
tt_nout <- run_nout(d, conds, 2, 0.75, "[3] MAIN 40 cases, DEMO 0.4")

# 핵심 조합의 적합도(표 4-3·그림 4-1용): OFFTAKE*SMALL*SUPPORT, OFFTAKE*SUPPORT
cat("\n[4] 핵심 조합 적합도\n")
print(pof("OFFTAKE*SMALL*SUPPORT", outcome = "OUT", data = d, relation = "sufficiency"))
print(pof("OFFTAKE*SUPPORT",       outcome = "OUT", data = d, relation = "sufficiency"))
print(pof("PORT*OFFTAKE*LOCAL*SMALL*SUPPORT", outcome = "OUT", data = d, relation = "sufficiency"))
print(pof("~SMALL*~SUPPORT",       outcome = "NOUT", data = d, relation = "sufficiency"))
print(pof("GRID*~OFFTAKE",         outcome = "NOUT", data = d, relation = "sufficiency"))

# 3. 강건성 ---------------------------------------------------------------
cat("\n\n######## 5. 강건성 ########\n")
# (a) 결과 보정 비교: 실증 0.6(v6 값)
d_v6 <- d; d_v6$OUT <- d_v6$OUT_v6; d_v6$NOUT <- 1 - d_v6$OUT
run_out(d_v6, conds, 2, 0.75, "(a) DEMO 0.6 (v6 coding)")
# (b) 다단계 사업 통합: GET H2 1·2·3, Lingen 1·2, European Energy I·II, Gigastack I·II, Aghada 2·3을 각 1건으로
d_ph <- subset(d, phase_keep == 1)
cat("\n(b) phase-collapsed N =", nrow(d_ph), "\n")
run_out(d_ph, conds, 2, 0.75, "(b) phase-collapsed")
run_out(d_ph, conds, 1, 0.75, "(b) phase-collapsed, n.cut 1")
run_nout(d_ph, conds, 2, 0.75, "(b) phase-collapsed")
# (c) 조건 하나씩 제외(5개 조건)
for (drop1 in conds) {
  cs <- setdiff(conds, drop1)
  run_out(d, cs, 2, 0.75, paste0("(c) drop ", drop1))
}
# (d) 일관성 기준 0.80 / 0.85
for (ic in c(0.80, 0.85)) run_out(d, conds, 2, ic, paste0("(d) incl.cut ", ic))
# (e) 행당 최소 사례 수 1
run_out(d, conds, 1, 0.75, "(e) n.cut 1")
# (f) 휴면·보류 제외(취소·성립만) 28건, n.cut 2와 1
d_strict <- subset(d, !(status %in% c("Dormant","On hold")))
cat("\n(f) strict N =", nrow(d_strict), "\n")
run_out(d_strict, conds, 2, 0.75, "(f) strict 28, n.cut 2")
run_out(d_strict, conds, 1, 0.75, "(f) strict 28, n.cut 1")
# (g) 제외 후보 포함 47건(실증 0.4 적용)
run_out(d47, conds, 2, 0.75, "(g) 47 cases")
# (h) 공적 지원 보정값: 국가·지방정부 보조 0.55 -> 0.67, 1 (성립·중단 모두)
for (v in c(0.67, 1)) {
  d_s <- d; d_s$SUPPORT[abs(d_s$SUPPORT - 0.55) < 1e-6] <- v
  run_out(d_s, conds, 2, 0.75, paste0("(h) SUPPORT 0.55 -> ", v))
  run_nout(d_s, conds, 2, 0.75, paste0("(h) SUPPORT 0.55 -> ", v))
}
# (i) 규모 경계 1GW: 200MW~1GW(0.33)를 0.67로
d_1gw <- d; d_1gw$SMALL[abs(d_1gw$SMALL - 0.33) < 1e-6] <- 0.67
run_out(d_1gw, conds, 2, 0.75, "(i) SMALL boundary 1GW")

# (j) 실증 사업 제외 37건: 실증 경로가 결과에 미치는 영향 확인
d_nodemo <- subset(d, status != "DEMO")
cat("\n(j) no-DEMO N =", nrow(d_nodemo), "\n")
run_out(d_nodemo, conds, 2, 0.75, "(j) DEMO excluded, 37 cases")
run_nout(d_nodemo, conds, 2, 0.75, "(j) DEMO excluded, 37 cases")

# (k) 수전해 위치(ONSHORE: 육상 1 / 해상 0)를 일곱째 조건으로 추가
conds7 <- c(conds, "ONSHORE")
run_out(d, conds7, 2, 0.75, "(k) 7 conditions incl. ONSHORE")
run_nout(d, conds7, 2, 0.75, "(k) 7 conditions incl. ONSHORE")

# (l) 용량 미발표 3건(Green Fuels Hamburg, RWE–ArcelorMittal, Dogger Bank Green Hydrogen)의 SMALL 1 -> 0.67 (2026-12-16 추가)
d_unk <- d; sel_unk <- grepl("Green Fuels|RWE-Arcelor|Dogger Bank", d_unk$case)
cat("\n(l) unknown-capacity cases rescored:", d_unk$case[sel_unk], "\n")
d_unk$SMALL[sel_unk] <- 0.67
run_out(d_unk, conds, 2, 0.75, "(l) unknown-capacity SMALL 0.67")
run_nout(d_unk, conds, 2, 0.75, "(l) unknown-capacity SMALL 0.67")

# 4. 그림 4-1: 핵심 조합 소속값 대 결과 소속값 ------------------------------
d$CORE <- pmin(d$OFFTAKE, d$SMALL, d$SUPPORT)
pdf("xyplot_core_v7.pdf", width = 6, height = 6)
try(XYplot(d$CORE, d$OUT, relation = "sufficiency", xlab = "OFFTAKE*SMALL*SUPPORT", ylab = "OUT"))
dev.off()
png("xyplot_core_v7.png", width = 1500, height = 1500, res = 250)
try(XYplot(d$CORE, d$OUT, relation = "sufficiency", xlab = "OFFTAKE*SMALL*SUPPORT", ylab = "OUT"))
dev.off()
write.csv(d[, c("id","case","status", conds, "OUT","CORE")], "xyplot_core_v7_data.csv", row.names = FALSE)

sink()
cat("\n완료: result_v7.txt, xyplot_core_v7.pdf/png, xyplot_core_v7_data.csv 확인\n")
