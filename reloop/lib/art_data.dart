// Ilustrasi reLoop dalam SVG. Kunci: i_ ikon garis, n_ ikon navigasi, m_ bagian maskot, s_ bagian adegan.
const artData = <String, String>{
  'phone':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="12" y="3" width="24" height="42" rx="6" fill="#3557f0"/><rect x="15" y="8" width="18" height="29" rx="2.5" fill="#e6ebff"/><path d="M25.500 14L18.500 24h4.500l-1 7.500 7.500-10.500h-4.500z" fill="#ff9f43"/><rect x="20.5" y="40" width="7" height="2" rx="1" fill="#9db2ff"/></svg>',
  'laptop':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="8" y="8" width="32" height="25" rx="4" fill="#3557f0"/><rect x="11.5" y="11.5" width="25" height="18" rx="2" fill="#e6ebff"/><rect x="15" y="15.5" width="11" height="3.5" rx="1.75" fill="#ff9f43"/><rect x="15" y="21.5" width="17" height="3.5" rx="1.75" fill="#9db2ff"/><path d="M3 33h42v2a6 6 0 0 1-6 6H9a6 6 0 0 1-6-6z" fill="#9db2ff"/><rect x="19" y="33" width="10" height="3" rx="1.5" fill="#3557f0"/></svg>',
  'battery':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="18" y="3" width="12" height="7" rx="2.5" fill="#ffd3a6"/><rect x="11" y="8" width="26" height="37" rx="6" fill="#ff9f43"/><path d="M11 31h26v8a6 6 0 0 1-6 6H17a6 6 0 0 1-6-6z" fill="#ffd3a6"/><path d="M26 14L17.500 27H23l-1.500 9.500L30.500 23H25z" fill="#3557f0"/></svg>',
  'plug':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="16" y="4" width="4.5" height="13" rx="2" fill="#9db2ff"/><rect x="27.5" y="4" width="4.5" height="13" rx="2" fill="#9db2ff"/><path d="M24 32v4c0 5 3 7 7 7h9" fill="none" stroke="#ff9f43" stroke-width="4" stroke-linecap="round"/><rect x="10" y="14" width="28" height="20" rx="7" fill="#3557f0"/><circle cx="24" cy="24" r="4" fill="#ff9f43"/><circle cx="24" cy="24" r="1.6" fill="#ffd3a6"/></svg>',
  'fan':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="21.5" y="32" width="5" height="9" rx="1" fill="#3557f0"/><rect x="12" y="39" width="24" height="6" rx="3" fill="#3557f0"/><circle cx="24" cy="19" r="16" fill="#9db2ff"/><circle cx="24" cy="19" r="12.5" fill="#e6ebff"/><path d="M24 19c-4-5-2-11 2-10.500 4 .5 3 7-2 10.500z" fill="#ff9f43"/><path d="M24 19c-4-5-2-11 2-10.500 4 .5 3 7-2 10.500z" fill="#ff9f43" transform="rotate(120 24 19)"/><path d="M24 19c-4-5-2-11 2-10.500 4 .5 3 7-2 10.500z" fill="#ff9f43" transform="rotate(240 24 19)"/><circle cx="24" cy="19" r="3" fill="#3557f0"/></svg>',
  'tv':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="20" y="34" width="8" height="7" rx="1" fill="#9db2ff"/><rect x="13" y="40" width="22" height="4.5" rx="2.25" fill="#3557f0"/><rect x="4" y="6" width="40" height="30" rx="5" fill="#3557f0"/><rect x="8" y="10" width="32" height="22" rx="2.5" fill="#e6ebff"/><circle cx="32" cy="16.5" r="3.2" fill="#ff9f43"/><path d="M8 29l8.500-9 7 7 4-4 12.500 8.500a2.500 2.500 0 0 1-2 .5H10.500A2.500 2.500 0 0 1 8 29z" fill="#9db2ff"/></svg>',
  'wallet':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="11" y="6" width="27" height="18" rx="3.5" fill="#ff9f43" transform="rotate(-7 24 15)"/><rect x="12" y="10" width="26" height="3.5" rx="0" fill="#ffd3a6" transform="rotate(-7 24 15)"/><rect x="4" y="14" width="40" height="29" rx="6" fill="#3557f0"/><path d="M44 23H33.500a5.500 5.500 0 0 0 0 11H44z" fill="#9db2ff"/><circle cx="34" cy="28.5" r="2.4" fill="#fff"/></svg>',
  'basket':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><rect x="12" y="5" width="11" height="18" rx="2.5" fill="#ffd3a6"/><rect x="12" y="10" width="11" height="5" rx="0" fill="#ff9f43"/><circle cx="31" cy="14" r="7" fill="#ff9f43"/><path d="M31 8c0-3 2-5 5-5 0 3-2 5-5 5z" fill="#9db2ff"/><path d="M6 22h36l-3.500 18a5 5 0 0 1-5 4H14.500a5 5 0 0 1-5-4z" fill="#3557f0"/><rect x="3" y="18" width="42" height="7" rx="3.5" fill="#9db2ff"/><rect x="15.5" y="29" width="3" height="10" rx="1.5" fill="#9db2ff"/><rect x="22.5" y="29" width="3" height="10" rx="1.5" fill="#9db2ff"/><rect x="29.5" y="29" width="3" height="10" rx="1.5" fill="#9db2ff"/></svg>',
  'gift':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path d="M24 14C20 3 10 3 10.500 8.500 11 13 18 14 24 14zM24 14c4-11 14-11 13.500-5.500C37 13 30 14 24 14z" fill="none" stroke="#ff9f43" stroke-width="3.500" stroke-linejoin="round"/><rect x="7" y="20" width="34" height="25" rx="4" fill="#3557f0"/><rect x="4" y="13" width="40" height="11" rx="3.5" fill="#5b7cff"/><rect x="20.5" y="13" width="7" height="32" rx="0" fill="#ff9f43"/></svg>',
  'box':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path d="M24 4l19 9.500L24 23 5 13.500z" fill="#ffd3a6"/><path d="M5 13.500L24 23v22L7 36.500a3.500 3.500 0 0 1-2-3z" fill="#ff9f43"/><path d="M43 13.500L24 23v22l17-8.500a3.500 3.500 0 0 0 2-3z" fill="#ee8427"/><path d="M14 9l19 9.500v7l4.500-2.300v-7L18.500 6.800z" fill="#3557f0"/></svg>',
  'pin':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><ellipse cx="24" cy="43" rx="10" ry="3" fill="#9db2ff"/><path d="M24 43s16-12.500 16-25a16 16 0 0 0-32 0c0 12.500 16 25 16 25z" fill="#3557f0"/><circle cx="24" cy="18" r="10" fill="#fff"/><path d="M25.500 10.500L18.500 20H23l-1 6 7.500-9.500H25z" fill="#ff9f43"/></svg>',
  'i_home':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/></g></svg>',
  'i_pin':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.800 12 21 12 21z"/><circle cx="12" cy="9.500" r="2.500"/></g></svg>',
  'i_gift':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12h16v8H4zM3 8h18v4H3zM12 8v12M12 8c-6 0-5-5-2.500-5S12 8 12 8s0-5 2.500-5S18 8 12 8z"/></g></svg>',
  'i_clock':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.500"/><path d="M12 7v5l3.500 2" fill="none"/></g></svg>',
  'i_phone':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/></g></svg>',
  'i_plug':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 3v5M15 3v5M6 8h12v3a6 6 0 0 1-12 0zM12 17v4"/></g></svg>',
  'i_wallet':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="13" rx="2"/><path d="M15 11h6v4h-6a2 2 0 0 1 0-4z"/></g></svg>',
  'i_basket':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10h18l-2 10H5zM8 10l3-6M16 10l-3-6"/></g></svg>',
  'i_plus':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 5v14M5 12h14"/></g></svg>',
  'i_user':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4.500 20a7.500 7.500 0 0 1 15 0"/></g></svg>',
  'i_mail':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="M4 7l8 6 8-6"/></g></svg>',
  'i_bell':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4"/></g></svg>',
  'i_logout':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M10 4H5v16h5M15 8l4 4-4 4M19 12H9"/></g></svg>',
  'i_minus':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12h14"/></g></svg>',
  'i_next':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 5l7 7-7 7"/></g></svg>',
  'i_back':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M20 12H4M11 5l-7 7 7 7"/></g></svg>',
  'i_check':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.500l4.500 4.500L19 7.500"/></g></svg>',
  'i_theme':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.500"/><path d="M12 3.500a8.500 8.500 0 0 1 0 17z" fill="#000"/></g></svg>',
  'i_info':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.500"/><path d="M12 11v5M12 8v.01"/></g></svg>',
  'n_home':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="#000" fill-opacity=".28"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/></g><g fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/></g></svg>',
  'n_pin':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="#000" fill-opacity=".28"><path d="M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.800 12 21 12 21z"/><circle cx="12" cy="9.500" r="2.500"/></g><g fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.800 12 21 12 21z"/><circle cx="12" cy="9.500" r="2.500"/></g></svg>',
  'n_gift':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="#000" fill-opacity=".28"><path d="M4 12h16v8H4zM3 8h18v4H3zM12 8v12M12 8c-6 0-5-5-2.500-5S12 8 12 8s0-5 2.500-5S18 8 12 8z"/></g><g fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12h16v8H4zM3 8h18v4H3zM12 8v12M12 8c-6 0-5-5-2.500-5S12 8 12 8s0-5 2.500-5S18 8 12 8z"/></g></svg>',
  'n_clock':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="#000" fill-opacity=".28"><circle cx="12" cy="12" r="8.500"/><path d="M12 7v5l3.500 2" fill="none"/></g><g fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8.500"/><path d="M12 7v5l3.500 2" fill="none"/></g></svg>',
  'avatar':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 44 44"><circle cx="22" cy="22" r="22" fill="#9db2ff"/><path d="M6 37a16 12 0 0 1 32 0 22 22 0 0 1-32 0z" fill="#1f45e0"/><path d="M18 24h8v5a4 4 0 0 1-8 0z" fill="#e09a63"/><path d="M12.500 18a9.500 10 0 0 1 19 0v3h-19z" fill="#26203a"/><rect x="14" y="11" width="16" height="17" rx="8" fill="#f6b983"/><path d="M13 18c0-8 5-10 9-10s9 2 9 10c-3-1-5-3-6-5-2 3-7 5-12 5z" fill="#26203a"/><path d="M18.700 19.500v1M25.300 19.500v1M19.500 23.500q2.500 2 5 0" fill="none" stroke="#26203a" stroke-width="1.500" stroke-linecap="round"/></svg>',
  'coin':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><circle cx="12" cy="12" r="12" fill="#ff9f43"/><circle cx="12" cy="12" r="9.5" fill="none" stroke="#ffd3a6" stroke-width="1.5"/><path d="M13.5 4.500L7 13h4.500l-1 6.500L17 11h-4.500z" fill="#331a00"/></svg>',
  'm_armL':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M20 62Q9 63 7 74" fill="none" stroke="#ffd3a6" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_armR':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M80 62Q92 61 94 50" fill="none" stroke="#ffd3a6" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_upL':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M20 62Q8 58 6 41" fill="none" stroke="#ffd3a6" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_upR':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M80 62Q92 58 94 41" fill="none" stroke="#ffd3a6" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_reach':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M80 62Q97 71 112 67" fill="none" stroke="#ffd3a6" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_body':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><rect x="38" y="4" width="24" height="14" rx="4" fill="#ffd3a6"/><rect x="18" y="14" width="64" height="94" rx="14" fill="#ff9f43"/><path d="M18 74h64v20a14 14 0 0 1-14 14H32a14 14 0 0 1-14-14z" fill="#ffd3a6"/><path d="M53 79L42 93h7l-2 10 11-14h-7z" fill="#331a00"/></svg>',
  'm_eyes':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M38 41v5M62 41v5" fill="none" stroke="#331a00" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_mouth':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M43 56q7 6 14 0" fill="none" stroke="#331a00" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  'm_happy':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 112"><path d="M33 45q5-8 10 0M57 45q5-8 10 0M41 55q9 11 18 0" fill="none" stroke="#331a00" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  's_phone':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><rect x="134" y="32" width="56" height="99" rx="11" fill="#3557f0"/><rect x="140" y="41" width="44" height="77" rx="4" fill="#e6ebff"/><rect x="155" y="123" width="14" height="3" rx="1.5" fill="#9db2ff"/></svg>',
  's_wave1':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><path d="M150 22a16 16 0 0 1 24 0" fill="none" stroke="#ff9f43" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  's_wave2':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><path d="M141 13a28 28 0 0 1 42 0" fill="none" stroke="#ff9f43" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  's_done':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><circle cx="190" cy="40" r="12" fill="#1f45e0"/><path d="M184.5 40l4 4 7-7.500" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  's_house':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><rect x="121" y="42" width="112" height="90" fill="#e6ebff"/><path d="M112 46L177 6l65 40z" fill="#3557f0" stroke="#3557f0" stroke-width="5" stroke-linejoin="round"/></svg>',
  's_glow':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><circle cx="203" cy="79" r="31" fill="#ffd97a" fill-opacity=".45"/></svg>',
  's_window':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><rect x="182" y="60" width="42" height="38" rx="5" fill="#3557f0"/><rect x="186" y="64" width="34" height="30" rx="2" fill="#7f8ab5"/></svg>',
  's_lit':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><rect x="186" y="64" width="34" height="30" rx="2" fill="#ffd97a"/></svg>',
  's_front':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><path d="M203 64v30M186 79h34" fill="none" stroke="#3557f0" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><rect x="128" y="56" width="42" height="60" rx="6" fill="#fff" stroke="#9db2ff" stroke-width="2.5"/><rect x="133" y="61" width="32" height="15" rx="2.5" fill="#18204a"/></svg>',
  's_coin':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><circle cx="182" cy="92" r="12" fill="#ff9f43"/><circle cx="182" cy="92" r="8.5" fill="none" stroke="#ffd3a6" stroke-width="2"/><path d="M183.5 85.500l-5 7h3.500l-1 6 5-7.500h-3.500z" fill="#331a00"/></svg>',
  's_wallet':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><g transform="translate(138 54) scale(1.8)"><rect x="11" y="6" width="27" height="18" rx="3.5" fill="#ff9f43" transform="rotate(-7 24 15)"/><rect x="12" y="10" width="26" height="3.5" rx="0" fill="#ffd3a6" transform="rotate(-7 24 15)"/><rect x="4" y="14" width="40" height="29" rx="6" fill="#3557f0"/><path d="M44 23H33.500a5.500 5.500 0 0 0 0 11H44z" fill="#9db2ff"/><circle cx="34" cy="28.5" r="2.4" fill="#fff"/></g></svg>',
  's_item0':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><g transform="translate(138 52) scale(1.8)"><rect x="7" y="4" width="12" height="20" rx="2.5" fill="#ffd3a6"/><rect x="7" y="10" width="12" height="6" fill="#ff9f43"/></g></svg>',
  's_item1':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><g transform="translate(138 52) scale(1.8)"><rect x="23" y="2" width="4" height="5" rx="1" fill="#1f45e0"/><path d="M22 7h6l1.500 4v13h-9V11z" fill="#ffd97a"/><rect x="20.5" y="14" width="9" height="5" fill="#fff"/></g></svg>',
  's_item2':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><g transform="translate(138 52) scale(1.8)"><circle cx="37" cy="15" r="6.5" fill="#ff9f43"/><path d="M37 9c0-3 2-5 5-5 0 3-2 5-5 5z" fill="#2bb7a3"/></g></svg>',
  's_basket':
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 260 150"><g transform="translate(138 52) scale(1.8)"><path d="M6 22h36l-3.500 18a5 5 0 0 1-5 4H14.500a5 5 0 0 1-5-4z" fill="#3557f0"/><rect x="3" y="18" width="42" height="7" rx="3.5" fill="#9db2ff"/><path d="M17 30.500v7M24 30.500v7M31 30.500v7" fill="none" stroke="#9db2ff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></g></svg>',
};
