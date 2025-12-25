
"use strict";

let Unmigrated = require('./Unmigrated.js');
let Simple = require('./Simple.js');
let MigratedImplicit = require('./MigratedImplicit.js');
let SubUnmigrated = require('./SubUnmigrated.js');
let Converged = require('./Converged.js');
let MigratedAddSub = require('./MigratedAddSub.js');
let SimpleMigrated = require('./SimpleMigrated.js');
let Renamed5 = require('./Renamed5.js');
let MigratedMixed = require('./MigratedMixed.js');
let PartiallyMigrated = require('./PartiallyMigrated.js');
let Constants = require('./Constants.js');
let MigratedExplicit = require('./MigratedExplicit.js');

module.exports = {
  Unmigrated: Unmigrated,
  Simple: Simple,
  MigratedImplicit: MigratedImplicit,
  SubUnmigrated: SubUnmigrated,
  Converged: Converged,
  MigratedAddSub: MigratedAddSub,
  SimpleMigrated: SimpleMigrated,
  Renamed5: Renamed5,
  MigratedMixed: MigratedMixed,
  PartiallyMigrated: PartiallyMigrated,
  Constants: Constants,
  MigratedExplicit: MigratedExplicit,
};
