import 'package:tattoo/screens/main/map/campus_map_facility.dart';

// A room-backed location uses a verified GeoServer feature ID. If the room ID
// cannot be located, searchQuery is a fallback string searched by place name.
// Include the building's name in searchQuery so the search can narrow matches.
// Example:
// CampusMapFacility(
//   nameZh: '工程學院辦公室',
//   buildingCode: 'A1T',
//   floorCode: '2F',
//   roomId: 'A1T_2F.96',
//   searchQuery: '第一教學大樓 工程學院辦公室',
// )
// Always provide the confirmed buildingCode and floorCode. If a facility cannot
// be tied to a room, omit roomId rather than using a nearby unrelated room.

const periodProductLocations = [
  CampusMapFacility(
    nameZh: '學務處衛生保健組',
    nameEn: 'Health Services Office',
    buildingCode: 'A2T',
    floorCode: '1F',
    roomId: 'A2T_1F.112',
    searchQuery: '第二教學大樓 衛保組辦公室',
  ),
  CampusMapFacility(
    nameZh: '工程學院辦公室',
    nameEn: 'College of Engineering Office',
    buildingCode: 'A1T',
    floorCode: '2F',
    roomId: 'A1T_2F.96',
    searchQuery: '第一教學大樓 工程學院辦公室',
  ),
  CampusMapFacility(
    nameZh: '工管系辦公室',
    nameEn: 'Industrial Engineering and Management Office',
    buildingCode: 'HR',
    floorCode: '8F',
    roomId: 'HR_8F.86',
    searchQuery: '宏裕科技大樓 工業工程與管理系辦公室',
  ),
  CampusMapFacility(
    nameZh: '工設系辦公室',
    nameEn: 'Industrial Design Office',
    buildingCode: 'DB',
    floorCode: '1F',
    roomId: 'DB_1F.3',
    searchQuery: '設計館 工設系辦公室',
  ),
  CampusMapFacility(
    nameZh: '電梯門廳置物櫃',
    nameEn: 'Elevator lobby locker',
    buildingCode: 'DB',
    floorCode: '7F',
    roomId: 'DB_7F.18',
    searchQuery: '設計館 門廳',
  ),
  CampusMapFacility(
    nameZh: '文發系茶水間',
    nameEn: 'Cultural Vocation Development pantry',
    buildingCode: 'GB',
    floorCode: '7F',
    roomId: 'GB_7F.31',
    searchQuery: '共同科館 茶水間',
  ),
  CampusMapFacility(
    nameZh: '創新前瞻科技研究學院辦公室',
    nameEn: 'Innovation Frontier Institute Office',
    buildingCode: 'AM',
    floorCode: '13F',
    roomId: 'AM_13F.38',
    searchQuery: '先鋒國際研發大樓 創新前瞻科技研究學院',
  ),
  CampusMapFacility(
    nameZh: '機電學院辦公室',
    nameEn: 'College of Mechanical and Electrical Engineering Office',
    buildingCode: 'CB',
    floorCode: '7F',
    roomId: 'CB_7F.10',
    searchQuery: '綜合科館 機電學院辦公室',
  ),
  CampusMapFacility(
    nameZh: '電資學院辦公室',
    nameEn: 'College of Electrical Engineering and Computer Science Office',
    buildingCode: 'CB',
    floorCode: '1F',
    roomId: 'CB_1F.23',
    searchQuery: '綜合科館 電資學院辦公室',
  ),
  // The floor plan does not identify the library service desk.
  CampusMapFacility(
    nameZh: '圖書資訊處服務櫃台',
    nameEn: 'Library service desk',
    buildingCode: 'LB',
    floorCode: '1F',
  ),
];

// https://osa.ntut.edu.tw/p/412-1041-13482.php?Lang=zh-tw
// These landmarks do not identify exact rooms.
const aedLocations = [
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'HR',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '打卡機旁',
    nameEn: 'By the time clock',
    buildingCode: 'CE',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '打卡機旁',
    nameEn: 'By the time clock',
    buildingCode: 'DB',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '衛生保健組',
    nameEn: 'Health Services Office',
    buildingCode: 'A2T',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '中庭',
    nameEn: 'Courtyard',
    buildingCode: 'A3T',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '出入口',
    nameEn: 'Entrance',
    buildingCode: 'CK',
    floorCode: 'B1',
  ),
  CampusMapFacility(
    nameZh: '世雄感恩演藝廳',
    nameEn: 'Shih-Hsiung Gratitude Performing Arts Hall',
    buildingCode: 'CB',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: 'ATM旁',
    nameEn: 'By the ATM',
    buildingCode: 'SE',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'B1D',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '出入口',
    nameEn: 'Entrance',
    buildingCode: 'B2D',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'EL',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'EL',
    floorCode: '4F',
  ),
  CampusMapFacility(
    nameZh: '信箱室',
    nameEn: 'Mailroom',
    buildingCode: 'AM',
    floorCode: '1F',
  ),
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'AM',
    floorCode: '9F',
  ),
  CampusMapFacility(
    nameZh: '電梯旁',
    nameEn: 'By the elevator',
    buildingCode: 'AD',
    floorCode: '1F',
  ),
];
