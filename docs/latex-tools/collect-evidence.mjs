import { build } from 'esbuild';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve, relative, join } from 'node:path';
import { createRequire } from 'node:module';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';

const root = resolve(import.meta.dirname, '../..');
const temp = join(root, 'tmp/design-docs');
// A documentation-only commit must not move the application baseline.
const commit = '92d41d3d1aa3c326eed96996a5ab63e4f8c0a212';
const documentDate = '2026-12-27';
const git = (...args) => execFileSync('git', args, { cwd: root, encoding: 'utf8' });
const commitDate = git('show', '-s', '--format=%cs', commit).trim();
const groups = [
  ['规则与客户接口', /^src\/(core|client)\/.*\.ts$/],
  ['原生宿主与画面脚本', /^native\/(rules\/.*\.ts|scripts\/.*\.gd)$/],
  ['Vitest 测试', /^tests\/.*\.test\.ts$/],
  ['原生测试、工具与固定用例', /^native\/tests\/.*\.(ts|mjs|py|gd|inc|tscn|json)$/],
  ['网页原型与资源目录', /^(src\/|public\/art\/manifest\.json$|index\.html$)/],
  ['媒体清单、图集与导入参数', /^native\/(source-assets\.json|assets\/.*\.(json|import))$/],
  ['构建、配置、规则数据与说明', /^(native\/[^/]+\.(py|mjs|tscn|cfg|godot|txt)|design\/classic-prototype-rules\.json|package(-lock)?\.json|tsconfig\.json|vite\.config\.ts)$/],
];

function symbolsIn(path, lines) {
  if (!/\.(ts|tsx|mjs|gd|inc|py)$/.test(path)) return [];
  const symbols = [];
  let owner = '';
  lines.forEach((line, i) => {
    const cls = line.match(/^(?:export )?class (\w+)/);
    if (cls) owner = cls[1];
    if (line === '}') owner = '';
    const decl = line.match(/^(?:export )?(?:async )?(?:function|class|(?:static )?func|def) (\w+)/)
      ?? line.match(/^(?:export )?const (\w+) = (?:async )?\([^)]*\)\s*=>/);
    const method = owner && line.match(/^  (?:private )?(?:async )?(\w+)\(/);
    if (decl || method) symbols.push({ name: decl ? decl[1] : owner + '.' + method[1], line: i + 1 });
  });
  return symbols;
}

const inventory = [];
for (const entry of git('ls-tree', '-rz', commit).split('\0').filter(Boolean)) {
  const [meta, path] = entry.split('\t');
  const group = groups.find(([, pattern]) => pattern.test(path))?.[0];
  if (!group) continue;
  const text = readFileSync(join(root, path), 'utf8').replace(/\r\n/g, '\n');
  // Compare normalized source text with the pinned Git blob before loading the rules.
  const blob = createHash('sha1').update('blob ' + Buffer.byteLength(text) + '\0').update(text).digest('hex');
  if (meta.split(' ')[2] !== blob) throw Error('Source differs from ' + commit + ': ' + path);
  const lines = text.replace(/\n$/, '').split('\n');
  inventory.push({
    path, group, lines: lines.length,
    sha256: createHash('sha256').update(text).digest('hex'),
    symbols: symbolsIn(path, lines),
  });
}
const tests = JSON.parse(readFileSync(join(temp, 'tests.json'), 'utf8').replace(/^\uFEFF/, ''));
const results = tests.testResults.map((suite) => ({
  path: relative(root, suite.name).replaceAll('\\', '/'),
  tests: suite.assertionResults.length,
  passed: suite.assertionResults.filter((test) => test.status === 'passed').length,
  status: suite.status,
})).sort((a, b) => a.path < b.path ? -1 : a.path > b.path ? 1 : 0);
const expected = inventory.filter((f) => f.group === 'Vitest 测试');
if (!tests.success || results.length !== expected.length ||
    results.some((r, i) => r.path !== expected[i].path || r.status !== 'passed' || r.tests !== r.passed) ||
    results.reduce((n, r) => n + r.tests, 0) !== tests.numTotalTests ||
    tests.numPassedTests !== tests.numTotalTests || tests.numFailedTests) {
  throw Error('Please supply a complete, passing Vitest JSON report for the pinned test files.');
}
const application = JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).version;
const project = readFileSync(join(root, 'native/project.godot'), 'utf8');
if (project.match(/^config\/version="([^"]+)"/m)?.[1] !== application) {
  throw Error('Application and Godot versions differ');
}
mkdirSync(temp, { recursive: true });
const bundle = join(temp, 'evidence.cjs');
await build({ stdin: { contents: `
export * from './src/core/content.ts';
export * from './src/core/research.ts';
export * from './src/core/commander.ts';
export * from './src/core/arsenal.ts';
export * from './src/core/engine.ts';
export * from './src/core/vip.ts';
export * from './src/core/growth.ts';
export * from './src/core/world.ts';
export * from './src/core/library.ts';
export * from './src/core/cargo.ts';
`, resolveDir: root, sourcefile: 'design-evidence.ts', loader: 'ts' }, outfile: bundle, bundle: true, platform: 'node', format: 'cjs', target: 'node24', logLevel: 'silent' });
const api = createRequire(import.meta.url)(bundle);
const esc = (value) => String(value).replace(/[\\&%$#_{}~^]/g, (c) => ({ '\\':'\\textbackslash{}','&':'\\&','%':'\\%','$':'\\$','#':'\\#','_':'\\_','{':'\\{','}':'\\}','~':'\\textasciitilde{}','^':'\\textasciicircum{}' }[c]));
const code = (s) => `\\code{${s}}`;
const row = (cells) => cells.join(' & ') + ' \\\\\n';
const number = (n) => Number(n).toLocaleString('en-US', { maximumFractionDigits: 2 });
const table = (spec, headings, rows) => {
  const header = '\\toprule ' + row(headings) + '\\midrule\n';
  return '\\begin{small}\n\\begin{longtable}{@{}' + spec + '@{}}\n'
    + header + '\\endfirsthead\n' + header + '\\endhead\n'
    + '\\midrule\\endfoot\n\\bottomrule\\endlastfoot\n'
    + rows.map(row).join('') + '\\end{longtable}\n\\end{small}\n';
};
const write = (folder, file, text) => { mkdirSync(join(root, 'docs', folder, 'generated'), { recursive: true }); writeFileSync(join(root, 'docs', folder, 'generated', file), text, 'utf8'); };
const counts = {
  application, commit, sourceFiles: inventory.length, testFiles: results.length,
  tests: tests.numTotalTests, passed: tests.numPassedTests, failed: tests.numFailedTests,
  units: api.unitList.length, research: api.researchTree.length,
  mainChapters: api.chapters.length, mainStages: api.stageNames.length,
  coreChapters: api.coreChapters.length, coreStages: api.dungeons.length,
  libraryEntries: api.fieldLibrary.entries.length,
};
const totals = groups.map(([group]) => ({
  group, files: inventory.filter((f) => f.group === group).length,
}));
const edition = {
  TSVersion: application, TSCommit: commit, TSShort: commit.slice(0, 7),
  TSCommitDate: commitDate, TSDocDate: documentDate,
  TSTestFiles: counts.testFiles, TSTests: counts.tests,
};
write('70-architecture-design', 'edition.tex', Object.entries(edition)
  .map(([key, value]) => '\\newcommand{\\' + key + '}{' + value + '}\n').join(''));
write('70-architecture-design', 'baseline.json', JSON.stringify({
  documentDate, ...counts, commitDate, groups: totals, testResults: results, inventory,
}, null, 2) + '\n');

let source = '\\chapter{源码定位与核对基线}\n';
source += '\\section{核对规模}\n';
source += '版本 ' + application + ' 对应提交 ' + code(edition.TSShort) + '。'
  + '共' + counts.units + '款车、' + counts.research + '项科技、' + counts.mainChapters + '章'
  + counts.mainStages + '关主线、' + counts.coreChapters + '章' + counts.coreStages
  + '关核心和' + counts.libraryEntries + '篇手册。Vitest 实测' + counts.testFiles + '个文件、'
  + counts.tests + '项测试，通过' + counts.passed + '项，失败' + counts.failed
  + '项。独立原生探针、性能复测与手工检查另计。\n';
source += table('P{92mm}r', ['核对类别', '文件数'],
  [...totals.map(({ group, files }) => [group, files]), ['合计', counts.sourceFiles]]);
source += '清单按提交中的相对路径核对，统一换行为 LF 后计算 SHA-256。'
  + code('generated/baseline.json') + ' 保存逐文件摘要、符号定位和各测试文件的实测项数。'
  + '未纳入 Git 的原始贴图、音频和发布包需要独立验收。\n';
source += '\\Needspace{46mm}\n\\section{规则、接口与原生实现}\n';
function anchor(file, name) {
  const entry = file.symbols.find((s) => s.name === name);
  if (!entry) throw Error('Missing implementation anchor: ' + file.path + ' ' + name);
  return code(name) + '~' + entry.line;
}
// Prefer public entry points over the first helper or class constructor in a module.
const primary = {
  'native/rules/bridge.ts': ['NativeStore', 'serve'],
  'native/rules/projection.ts': ['ViewChannel', 'ArchiveProjection'],
  'native/scripts/construction_list.gd': ['_add_row', 'sync'],
  'native/scripts/rest_summary.gd': ['show_summary', '_fit_panel'],
  'native/scripts/terrain.gd': ['_make', 'layer'],
  'src/core/archive.ts': ['trimArchive', 'archiveRows'],
  'src/core/arsenal.ts': ['productionQuote', 'repairAllQuote'],
  'src/core/attributes.ts': ['unitAttributes', 'attributeSheet'],
  'src/core/battle.ts': ['army', 'simulate'],
  'src/core/cargo.ts': ['unitLoad', 'expeditionLoad'],
  'src/core/combat_research.ts': ['defenseStats', 'combatModifiers'],
  'src/core/engine.ts': ['advance', 'execute'],
  'src/core/growth.ts': ['milestoneCurve', 'workDuration'],
  'src/core/library.ts': ['resolveText', 'searchLibrary'],
  'src/core/power.ts': ['powerUnits', 'powerOverview'],
  'src/core/research.ts': ['researchRequirements', 'researchEffect'],
  'src/core/storage.ts': ['parseSave', 'updateSave'],
  'src/core/vip.ts': ['vipBenefits', 'queueView'],
  'src/core/world.ts': ['mineCapacity', 'settleWorld'],
};
source += table('P{64mm}rP{82mm}', ['文件','行数','主要符号与起始行'],
  inventory.filter((f) => f.group === groups[0][0] || f.group === groups[1][0])
    .map((f) => [
      code(f.path), number(f.lines),
      (primary[f.path] ?? f.symbols.slice(0, 2).map((s) => s.name))
        .map((name) => anchor(f, name)).join('、') || '类型、常量或数据',
    ]));
source += '\\Needspace{44mm}\n\\section{常用问题定位}\n';
const wanted = {
  'src/core/engine.ts': [
    ['命令与时间推进', 'execute', 'advance'], ['分段结算', 'advanceInPlace'],
    ['开始和完成作业', 'startJob', 'finishJob'], ['行军抵达', 'resolveArrival'],
    ['可用编队', 'formationAvailability'], ['状态不变量', 'assertState'],
    ['战报归档', 'sealReports'], ['事务副本', 'transactionCopy'],
  ],
  'src/core/battle.ts': [
    ['部队与指挥属性', 'army', 'commanderStats'], ['攻击范围', 'attackSlots'],
    ['连击概率', 'extraFireChance'], ['战斗模拟', 'simulate'],
  ],
  'src/core/arsenal.ts': [
    ['生产报价', 'productionQuote'], ['批量送修', 'repairAllQuote'],
    ['核心守军与门槛', 'dungeonArmy', 'dungeonBlock'],
  ],
  'src/core/power.ts': [
    ['单车与总战力', 'unitPower', 'powerOverview'], ['自动组队', 'arrangedFormation'],
  ],
  'src/core/attributes.ts': [['单车属性', 'unitAttributes'], ['编队属性', 'attributeSheet']],
  'src/core/storage.ts': [['规范化与读档', 'canonical', 'parseSave'], ['写入存档', 'updateSave']],
  'src/core/validate.ts': [['结构校验', 'validateShape']],
  'native/rules/bridge.ts': [
    ['原子写入', 'NativeStore.atomic'], ['进程初始化', 'NativeStore.boot'],
    ['时间同步', 'NativeStore.tick'], ['视图汇总', 'NativeStore.view'],
    ['请求分派', 'NativeStore.handle'], ['服务入口', 'serve'],
  ],
  'native/rules/projection.ts': [
    ['视图差量', 'ViewChannel.encode'], ['战报投影', 'ArchiveProjection.project'],
    ['敌军属性去重', 'EnemyProfiles.encode'],
  ],
  'native/scripts/game.gd': [
    ['拉起规则进程', '_start_runtime'], ['资源预热', '_warm_assets'], ['逐帧处理', '_process'],
    ['请求与命令', 'request', 'command'], ['接收回复', '_response'], ['页面切换', '_navigate'],
    ['采集预估', '_gather_estimate'], ['战斗播放', '_battle_step'],
    ['地图等级牌', '_map_level_size', '_map_badge'], ['退出与音频', '_request_quit', '_release_audio'],
    ['开火间隔', '_next_fire_interval'], ['科研测试定位', '_research36_seek'],
  ],
  'native/source_assets.py': [['恢复与校验', 'restore', 'install_missing'], ['打包素材', 'pack']],
};
source += table('P{36mm}P{48mm}P{71mm}', ['问题','文件','符号与起始行'], Object.entries(wanted).flatMap(([path, topics]) => {
  const file = inventory.find((f) => f.path === path);
  return topics.map(([topic, ...names]) => [topic, code(path), names.map((name) => anchor(file, name)).join('、')]);
}));
write('70-architecture-design', 'source-map.tex', source);

let rulesTex = '\\chapter{从源码生成的规则附表}\n本附录从核对过版本的规则模块读取数据。大数保留精确整数。生产秒数为未应用科技、车间与VIP前的单辆基础工时。\n';
rulesTex += '\\section{' + counts.units + '款车辆的基础战斗参数}\n基础载重取自\\code{baseUnitLoad}，最多保留两位小数。实际载重由\\code{unitLoad}应用科技后逐车向下取整。\n';
rulesTex += table('P{35mm}P{24mm}rrrrr',['车型ID','名称','攻击','生命','防御','基础载重','解锁级'],api.unitList.map(u=>[code(u.unitId),esc(u.name),number(u.attack),number(u.hp),number(u.defense),number(api.baseUnitLoad(u.unitId)),String(u.unlock.factoryLevel)]));
rulesTex += '\\clearpage\n\\section{制造配方与单辆基础工时}\n费用列依次为铁、油、铅、钛；制造不另外收取水晶。实际费用再应用材料利用科技，实际工时见正文。改装收相邻阶成本差额，高阶核心另计。\n';
rulesTex += table('P{32mm}rrrrr',['车型ID','铁','油','铅','钛','生产秒'],api.unitList.map(u=>[code(u.unitId),...['iron','oil','lead','titanium'].map(r=>number(u.cost[r]??0)),number(u.productionSeconds)]));
rulesTex += '\\clearpage\n\\section{维修配方和单辆基础工时}\n以下为规则文件的维修原价；材料节省影响实际资源费，高阶车维修不另耗核心。\n';
rulesTex += table('P{32mm}rrrrrr',['车型ID','铁','油','铅','钛','水晶','维修秒'],api.unitList.map(u=>[code(u.unitId),...['iron','oil','lead','titanium','crystal'].map(r=>number(u.repairCost[r]??0)),number(u.repairSeconds)]));
rulesTex += '\\clearpage\n\\section{' + counts.research + '项科技节点及前置}\n目标等级为\\(n\\)时，实验室最低要求为表中等级与\\(n\\)的较大者。前置要求取表中等级与\\(\\lceil n/2\\rceil\\)的较大者。玩家科研上限120级。\n';
rulesTex += table('P{24mm}P{30mm}P{18mm}rP{50mm}',['名称','ID','分支','实验室','初始前置'],api.researchTree.map(t=>[esc(t.name),code(t.id),esc(({economy:'经济',industry:'工业',logistics:'后勤',combat:'战斗'})[t.branch]),String(t.lab),t.prerequisites.map(p=>code(p.id)+' '+p.level).join('；')||'无']));
rulesTex += '\\clearpage\n\\section{普通与核心章节目录}\n主线和核心每章均有16关。厂级为核心副本准入门槛。车辆最高七阶，守军科技和兵力随章节增长。\n';
rulesTex += '{\\renewcommand{\\arraystretch}{1.1}\n';
rulesTex += table('rP{30mm}P{30mm}rP{48mm}',['章','普通战役','核心副本','厂级','核心每格兵力 / 科技区间'],api.chapters.map((c,i)=>[String(i+1),esc(c.name),esc(api.coreChapters[i]??'--'),api.coreCurves[i]?[...new Set(api.coreCurves[i].gate)].join('--'):'--',api.coreCurves[i]?`${api.coreCurves[i].count.join('--')} / ${api.coreCurves[i].tech.join('--')}`:'--']));
rulesTex += '}\n';
rulesTex += '\\clearpage\n\\section{基础经济曲线采样}\n指挥中心、资源场与仓库同级，科技与VIP均为0级。指挥中心6级前钛矿时产为0。容量和保护额度均按单种资源计算。\n';
const sample = api.newGame('docs', '经济曲线核对', Date.parse(documentDate + 'T00:00:00+08:00'), 41);
const resources = ['iron','oil','lead','titanium','crystal'];
rulesTex += table('rrrrrrrr', ['等级','铁/时','油/时','铅/时','钛/时','晶/时','仓容','保护额度'],
  [1,5,6,20,40,60,80,100,119,120].map(level => {
    const buildings = Object.fromEntries(Object.keys(sample.buildings).map(key => [key, level]));
    const state = { ...sample, buildings };
    return [level, ...resources.map(r => api.rate(state, r)), api.capacity(state), api.protectedAmount(state)].map(number);
  }));
rulesTex += '\\Needspace{80mm}\n\\section{升级工时锚点}\n等级为当前等级，下一等级工时从当前锚点求值；120级的曲线数据仅用于连续性定义，实际玩家升级已封顶。项目系数、可变工序加速、VIP免费时长另算。锚点之间为对数插值，小时辅助列显示两位小数。\n';
rulesTex += table('rrrrr',['当前等级','建筑毫秒','科研毫秒','建筑小时','科研小时'],[0,1,6,12,20,40,60,80,100,119,120].map(l=>[String(l),number(api.buildingBaseTime(l)),number(api.researchBaseTime(l)),number(api.buildingBaseTime(l)/3600000),number(api.researchBaseTime(l)/3600000)]));
rulesTex += '\\Needspace{85mm}\n\\section{VIP工位与免费时长}\n工业、科研、维修等待位固定为3，VIP不额外增加这些等待位。累计模拟金币达到门槛时采用最高适用档。\n';
rulesTex += table('rrrrrr',['VIP','累计模拟金币','建筑并行','远征队数','免费分钟','每日金币'],api.vipLevels.map(v=>[v.level,number(v.threshold),v.building,v.marches,v.freeMinutes,v.dailyGold].map(String)));
rulesTex += '\\section{VIP速度、经验与仓容加成}\n数值单位为百分比。工作速度加成只影响可变工序。制造和改装还要叠加本厂等级，维修没有独立的VIP速度加成。整单免费分钟另按附表A.8处理。\n';
rulesTex += table('rrrrrrr',['VIP','制造','改装','科研','经验','仓容','行军速度'],api.vipLevels.map(v=>[v.level,v.production,v.refit,v.research,v.xp,v.storage,v.marchSpeed].map(String)));
rulesTex += '\\src{src/core/vip.ts}{vipLevels, vipBenefits, freeTime}\n';
write('71-detailed-design','rules-tables.tex',rulesTex);
console.log(JSON.stringify(counts,null,2));
