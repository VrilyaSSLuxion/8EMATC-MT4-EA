# Testfassung des EA: identisch zum Original, nur die Abbruch-Regel fuer den Tester kommt dazu
import sys, io
src, dst = sys.argv[1], sys.argv[2]
t = io.open(src, encoding='cp1252', newline='').read()
nl = '\r\n' if '\r\n' in t else '\n'
add = nl.join([
 '//--- NUR BACKTEST: Test abbrechen, sobald die Equity unter X % vom Startkapital faellt (0 = aus)',
 'input double InpTestStopEquityPct = 50;   // [BACKTEST] Abbruch unter % Equity vom Startkapital (0 = aus)',
 'double g_testStartBalance = 0.0;',
 'bool   g_testStopped      = false;',
 ''])
a = 'int OnInit()' + nl + '  {' + nl
assert t.count(a) == 1
t = t.replace(a, add + a + '   if(g_testStartBalance <= 0.0) g_testStartBalance = AccountBalance();' + nl, 1)
b = 'void OnTick()  { RunCycle(true);  }'
assert t.count(b) == 1
t = t.replace(b, nl.join([
 'void OnTick()',
 '  {',
 '   if(IsTesting() && InpTestStopEquityPct > 0.0 && g_testStartBalance > 0.0',
 '      && AccountEquity() < g_testStartBalance * InpTestStopEquityPct / 100.0)',
 '     {',
 '      if(!g_testStopped)',
 '        {',
 '         g_testStopped = true;',
 '         Print("TESTSTOP ", TimeToString(TimeCurrent(), TIME_DATE|TIME_MINUTES), " Equity ", DoubleToString(AccountEquity(), 2));',
 '         ExpertRemove();',
 '        }',
 '      return;',
 '     }',
 '   RunCycle(true);',
 '  }']), 1)
io.open(dst, 'w', encoding='cp1252', newline='').write(t)
print('ok', dst)
