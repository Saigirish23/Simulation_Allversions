
"use strict";

let TestStringInt = require('./TestStringInt.js');
let TestEmpty = require('./TestEmpty.js');
let TestArray = require('./TestArray.js');
let TestWithHeader = require('./TestWithHeader.js');
let FixedLengthStringArray = require('./FixedLengthStringArray.js');
let WithHeader = require('./WithHeader.js');
let VariableLengthStringArray = require('./VariableLengthStringArray.js');
let FixedLength = require('./FixedLength.js');
let WithMemberNamedHeaderThatIsNotAHeader = require('./WithMemberNamedHeaderThatIsNotAHeader.js');
let EmbeddedExternal = require('./EmbeddedExternal.js');
let VariableLength = require('./VariableLength.js');
let ArrayOfVariableLength = require('./ArrayOfVariableLength.js');
let HeaderNotFirstMember = require('./HeaderNotFirstMember.js');
let ArrayOfFixedLength = require('./ArrayOfFixedLength.js');
let WithDuration = require('./WithDuration.js');
let VariableLengthArrayOfExternal = require('./VariableLengthArrayOfExternal.js');
let FixedLengthArrayOfExternal = require('./FixedLengthArrayOfExternal.js');
let EmbeddedFixedLength = require('./EmbeddedFixedLength.js');
let EmbeddedVariableLength = require('./EmbeddedVariableLength.js');
let CustomHeader = require('./CustomHeader.js');
let WithTime = require('./WithTime.js');
let Constants = require('./Constants.js');
let ThroughputMessage = require('./ThroughputMessage.js');
let LatencyMessage = require('./LatencyMessage.js');
let Point32 = require('./Point32.js');
let PointCloud = require('./PointCloud.js');
let ChannelFloat32 = require('./ChannelFloat32.js');

module.exports = {
  TestStringInt: TestStringInt,
  TestEmpty: TestEmpty,
  TestArray: TestArray,
  TestWithHeader: TestWithHeader,
  FixedLengthStringArray: FixedLengthStringArray,
  WithHeader: WithHeader,
  VariableLengthStringArray: VariableLengthStringArray,
  FixedLength: FixedLength,
  WithMemberNamedHeaderThatIsNotAHeader: WithMemberNamedHeaderThatIsNotAHeader,
  EmbeddedExternal: EmbeddedExternal,
  VariableLength: VariableLength,
  ArrayOfVariableLength: ArrayOfVariableLength,
  HeaderNotFirstMember: HeaderNotFirstMember,
  ArrayOfFixedLength: ArrayOfFixedLength,
  WithDuration: WithDuration,
  VariableLengthArrayOfExternal: VariableLengthArrayOfExternal,
  FixedLengthArrayOfExternal: FixedLengthArrayOfExternal,
  EmbeddedFixedLength: EmbeddedFixedLength,
  EmbeddedVariableLength: EmbeddedVariableLength,
  CustomHeader: CustomHeader,
  WithTime: WithTime,
  Constants: Constants,
  ThroughputMessage: ThroughputMessage,
  LatencyMessage: LatencyMessage,
  Point32: Point32,
  PointCloud: PointCloud,
  ChannelFloat32: ChannelFloat32,
};
