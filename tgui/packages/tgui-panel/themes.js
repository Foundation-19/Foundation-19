/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

export const THEMES = ['light', 'dark'];

const COLOR_DARK_BG = '#202020';
const COLOR_DARK_BG_DARKER = '#171717';
const COLOR_DARK_TEXT = '#a4bad6';

// Daedalusdock SCP-terminal palette — used when the user selects the
// "Daedalus Chat" style: the whole client skin (stat panel, info window,
// output, buttons) matches the goon terminal look.
const DAEDALUS_BG = '#0a0a0c';
const DAEDALUS_BG_DARKER = '#08080a';
const DAEDALUS_TEXT = '#c8c8c8';
const DAEDALUS_AMBER = '#d4a017';
const DAEDALUS_DARK_RED = '#5c0000';
const DAEDALUS_RED = '#8b0000';
const DAEDALUS_BORDER = '#2a2a30';

let setClientThemeTimer = null;

/**
 * Darkmode preference, originally by Kmc2000.
 *
 * This lets you switch client themes by using winset.
 *
 * chatStyle selects between the F19 dark palette and the daedalusdock
 * SCP-terminal palette ("Daedalus Chat" style restyles the stat panel
 * and window chrome to match).
 *
 * If you change ANYTHING in interface/skin.dmf you need to change it here.
 *
 * There's no way round it. We're essentially changing the skin by hand.
 * It's painful but it works, and is the way Lummox suggested.
 */
export const setClientTheme = (name, chatStyle) => {
  // Transmit once for fast updates and again in a little while in case we won
  // the race against statbrowser init.
  clearInterval(setClientThemeTimer);
  Byond.command(`.output statbrowser:set_theme ${name}`);
  setClientThemeTimer = setTimeout(() => {
    Byond.command(`.output statbrowser:set_theme ${name}`);
  }, 1500);

  if (name === 'light') {
    return Byond.winset({
      // Main windows
      'mainwindow.background-color': 'none',
      'mainwindow.text-color': '#000000',
      'info.background-color': 'none',
      'info.text-color': '#000000',
      'infowindow.background-color': 'none',
      'infowindow.text-color': '#000000',
      'split.background-color': 'none',
      'split.text-color': '#000000',
      'browseroutput.background-color': 'none',
      'browseroutput.text-color': '#000000',
      'outputwindow.background-color': 'none',
      'outputwindow.text-color': '#000000',
      // Buttons
      'changelog.background-color': 'none',
      'changelog.text-color': '#000000',
      'rules.background-color': 'none',
      'rules.text-color': '#000000',
      'wiki.background-color': 'none',
      'wiki.text-color': '#000000',
      'lore.background-color': 'none',
      'lore.text-color': '#000000',
      'github.background-color': 'none',
      'github.text-color': '#000000',
      'discord.background-color': 'none',
      'discord.text-color': '#000000',
      // Status and verb tabs
      'output.background-color': 'none',
      'output.text-color': '#000000',
      'statwindow.background-color': 'none',
      'statwindow.text-color': '#000000',
      // Say, OOC, me Buttons etc.
      'saybutton.background-color': 'none',
      'saybutton.text-color': '#000000',
      'oocbutton.background-color': 'none',
      'oocbutton.text-color': '#000000',
      'mebutton.background-color': 'none',
      'mebutton.text-color': '#000000',
      'asset_cache_browser.background-color': 'none',
      'asset_cache_browser.text-color': '#000000',
      'tooltip.background-color': 'none',
      'tooltip.text-color': '#000000',
      'input.background-color': '#FFFFFF',
      'input.text-color': '#000000',
    });
  }
  if (name === 'dark') {
    // Daedalus Chat style: SCP-terminal palette for the entire skin —
    // stat panel tabs, status/verb output, info window, buttons.
    if (chatStyle === 'new') {
      return Byond.winset({
        // Main windows
        'mainwindow.background-color': DAEDALUS_BG,
        'mainwindow.text-color': DAEDALUS_TEXT,
        'info.background-color': DAEDALUS_BG,
        'info.text-color': DAEDALUS_TEXT,
        'infowindow.background-color': DAEDALUS_BG,
        'infowindow.text-color': DAEDALUS_TEXT,
        'split.background-color': DAEDALUS_BG,
        'split.text-color': DAEDALUS_TEXT,
        'browseroutput.background-color': DAEDALUS_BG,
        'browseroutput.text-color': DAEDALUS_TEXT,
        'outputwindow.background-color': DAEDALUS_BG,
        'outputwindow.text-color': DAEDALUS_TEXT,
        // Buttons
        'changelog.background-color': DAEDALUS_DARK_RED,
        'changelog.text-color': DAEDALUS_AMBER,
        'rules.background-color': DAEDALUS_DARK_RED,
        'rules.text-color': DAEDALUS_AMBER,
        'wiki.background-color': DAEDALUS_DARK_RED,
        'wiki.text-color': DAEDALUS_AMBER,
        'lore.background-color': DAEDALUS_DARK_RED,
        'lore.text-color': DAEDALUS_AMBER,
        'github.background-color': DAEDALUS_BORDER,
        'github.text-color': DAEDALUS_TEXT,
        'discord.background-color': DAEDALUS_RED,
        'discord.text-color': DAEDALUS_AMBER,
        // Status and verb tabs (the stat panel)
        'stat.background-color': DAEDALUS_BG_DARKER,
        'stat.tab-background-color': DAEDALUS_BG,
        'stat.text-color': DAEDALUS_TEXT,
        'stat.tab-text-color': DAEDALUS_TEXT,
        'stat.prefix-color': DAEDALUS_TEXT,
        'stat.suffix-color': DAEDALUS_TEXT,
        'output.background-color': DAEDALUS_BG_DARKER,
        'output.text-color': DAEDALUS_TEXT,
        'statwindow.background-color': DAEDALUS_BG_DARKER,
        'statwindow.text-color': DAEDALUS_TEXT,
        // Say, OOC, me Buttons etc.
        'saybutton.background-color': DAEDALUS_BG,
        'saybutton.text-color': DAEDALUS_AMBER,
        'oocbutton.background-color': DAEDALUS_BG,
        'oocbutton.text-color': DAEDALUS_AMBER,
        'mebutton.background-color': DAEDALUS_BG,
        'mebutton.text-color': DAEDALUS_AMBER,
        'asset_cache_browser.background-color': DAEDALUS_BG,
        'asset_cache_browser.text-color': DAEDALUS_TEXT,
        'tooltip.background-color': DAEDALUS_BG,
        'tooltip.text-color': DAEDALUS_TEXT,
        'input.background-color': DAEDALUS_BG_DARKER,
        'input.text-color': DAEDALUS_TEXT,
      });
    }
    // Old chat style: original F19 palette
    Byond.winset({
      // Main windows
      'mainwindow.background-color': COLOR_DARK_BG,
      'mainwindow.text-color': COLOR_DARK_TEXT,
      'info.background-color': COLOR_DARK_BG,
      'info.text-color': COLOR_DARK_TEXT,
      'infowindow.background-color': COLOR_DARK_BG,
      'infowindow.text-color': COLOR_DARK_TEXT,
      'split.background-color': COLOR_DARK_BG,
      'split.text-color': COLOR_DARK_TEXT,
      'browseroutput.background-color': COLOR_DARK_BG,
      'browseroutput.text-color': COLOR_DARK_TEXT,
      'outputwindow.background-color': COLOR_DARK_BG,
      'outputwindow.text-color': COLOR_DARK_TEXT,
      // Buttons
      'changelog.background-color': '#494949',
      'changelog.text-color': COLOR_DARK_TEXT,
      'rules.background-color': '#494949',
      'rules.text-color': COLOR_DARK_TEXT,
      'wiki.background-color': '#494949',
      'wiki.text-color': COLOR_DARK_TEXT,
      'lore.background-color': '#494949',
      'lore.text-color': COLOR_DARK_TEXT,
      'github.background-color': '#494949',
      'github.text-color': COLOR_DARK_TEXT,
      'discord.background-color': '#494949',
      'discord.text-color': COLOR_DARK_TEXT,
      // Status and verb tabs
      'output.background-color': COLOR_DARK_BG_DARKER,
      'output.text-color': COLOR_DARK_TEXT,
      'statwindow.background-color': COLOR_DARK_BG_DARKER,
      'statwindow.text-color': COLOR_DARK_TEXT,
      // Say, OOC, me Buttons etc.
      'saybutton.background-color': COLOR_DARK_BG,
      'saybutton.text-color': COLOR_DARK_TEXT,
      'oocbutton.background-color': COLOR_DARK_BG,
      'oocbutton.text-color': COLOR_DARK_TEXT,
      'mebutton.background-color': COLOR_DARK_BG,
      'mebutton.text-color': COLOR_DARK_TEXT,
      'asset_cache_browser.background-color': COLOR_DARK_BG,
      'asset_cache_browser.text-color': COLOR_DARK_TEXT,
      'tooltip.background-color': COLOR_DARK_BG,
      'tooltip.text-color': COLOR_DARK_TEXT,
      'input.background-color': COLOR_DARK_BG_DARKER,
      'input.text-color': COLOR_DARK_TEXT,
    });
  }
};
