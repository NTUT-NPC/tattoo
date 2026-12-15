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

// https://osa.ntut.edu.tw/p/404-1041-156119.php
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
    nameZh: '設計學院7樓電梯門廳置物櫃',
    nameEn: 'Design Building 7F elevator lobby locker',
    buildingCode: "DB",
    floorCode: "7F",
    roomId: "DB_7F.24",
    searchQuery: '設計館 電梯 7F',
  ),
  CampusMapFacility(
    nameZh: '文發系茶水間',
    nameEn: 'Cultural Vocation Development pantry',
    buildingCode: 'GB',
    floorCode: '7F',
    roomId: 'GB_7F.31',
    searchQuery: '共同科館 茶水間 7F',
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
    buildingCode: "LB",
    floorCode: "1F",
    roomId: "LB_1F.2",
    searchQuery: '圖書館 圖書館 1F',
  ),
];

// https://osa.ntut.edu.tw/p/412-1041-13482.php
const aedLocations = [
  CampusMapFacility(
    nameZh: '宏裕科技大樓1樓電梯旁',
    nameEn: 'Hong-Yue Building 1F, by the elevator',
    buildingCode: 'HR',
    floorCode: '1F',
    roomId: 'HR_1F.47',
    searchQuery: '宏裕科技大樓 108 1F',
  ),
  CampusMapFacility(
    nameZh: '土木館正門外側打卡機旁',
    nameEn: 'By the time clock outside the Civil Engineering Building entrance',
    buildingCode: 'CE',
    floorCode: '1F',
    roomId: 'CE_1F.30',
    searchQuery: '土木館 走道 1F',
  ),
  CampusMapFacility(
    nameZh: '設計館正門外側打卡機旁',
    nameEn: 'By the time clock outside the Design Building entrance',
    buildingCode: 'DB',
    floorCode: '1F',
    roomId: 'DB_1F.86',
    searchQuery: '設計館 走道 1F',
  ),
  CampusMapFacility(
    nameZh: '衛生保健組外側走道',
    nameEn: 'Corridor outside the Health Services Office',
    buildingCode: 'A2T',
    floorCode: '1F',
    roomId: 'A2T_1F.176',
    searchQuery: '第二教學大樓 衛保組辦公室',
  ),
  CampusMapFacility(
    nameZh: '第三教學大樓中庭近廁所',
    nameEn: 'Courtyard near the restroom, Third Teaching Building',
    buildingCode: 'A3T',
    floorCode: '1F',
    roomId: 'A3T_1F.52',
    searchQuery: '第三教學大樓 無障礙廁所 1F',
  ),
  CampusMapFacility(
    nameZh: '學生活動中心超商外樓梯',
    nameEn: 'Stairs outside the convenience store, Student Activity Center',
    buildingCode: 'CK',
    floorCode: 'B1',
    roomId: 'CK_B1.10',
    searchQuery: '學生活動中心 B112',
  ),
  CampusMapFacility(
    nameZh: '世雄感恩演藝廳外側牆壁',
    nameEn: 'Outer wall of Shih-Hsiung Gratitude Performing Arts Hall',
    buildingCode: 'CB',
    floorCode: '1F',
    roomId: 'CB_1F.3',
    searchQuery: '綜合科館 125',
  ),
  CampusMapFacility(
    nameZh: '忠孝東路警衛室ATM旁',
    nameEn: 'By the ATM at the Zhongxiao E. Rd. guard room',
    buildingCode: 'SE',
    floorCode: '1F',
    roomId: 'SE_1F.2',
    searchQuery: '忠孝東路警衛室 提款機',
  ),
  CampusMapFacility(
    nameZh: '一舍靠管理室電梯旁',
    nameEn: 'Dorm 1, by the elevator next to the manager office',
    buildingCode: 'B1D',
    floorCode: '1F',
    roomId: 'B1D_1F.29',
    searchQuery: '學生第一宿舍 管理員室',
  ),
  CampusMapFacility(
    nameZh: '二舍管理室對面',
    nameEn: 'Dorm 2, opposite the manager office',
    buildingCode: 'B2D',
    floorCode: '1F',
    roomId: 'B2D_1F.74',
    searchQuery: '學生第二宿舍 管理員室',
  ),
  CampusMapFacility(
    nameZh: '億光大樓1樓電梯對面',
    nameEn: 'Everlight Building 1F, opposite the elevator',
    buildingCode: 'EL',
    floorCode: '1F',
    roomId: 'EL_1F.8',
    searchQuery: '億光大樓 甲梯廳 1F',
  ),
  CampusMapFacility(
    nameZh: '億光大樓4樓電梯玄關',
    nameEn: 'Everlight Building 4F elevator foyer',
    buildingCode: 'EL',
    floorCode: '4F',
    roomId: 'EL_4F.100',
    searchQuery: '億光大樓 甲梯廳 4F',
  ),
  CampusMapFacility(
    nameZh: '先鋒大樓管理桌對面',
    nameEn: 'Pioneer Building, opposite the reception desk',
    buildingCode: 'AM',
    floorCode: '1F',
    roomId: 'AM_1F.47',
    searchQuery: '先鋒大樓 門廳 1F',
  ),
  CampusMapFacility(
    nameZh: '先鋒大樓9樓電梯旁',
    nameEn: 'Pioneer Building 9F, by the elevator',
    buildingCode: 'AM',
    floorCode: '9F',
    roomId: 'AM_9F.55',
    searchQuery: '先鋒大樓 梯廳 9F',
  ),
  CampusMapFacility(
    nameZh: '行政大樓一樓廁所外',
    nameEn: 'Administration Building, outside the 1F restroom',
    buildingCode: 'AD',
    floorCode: '1F',
    roomId: 'AD_1F.37',
    searchQuery: '行政大樓 男廁 1F',
  ),
];
