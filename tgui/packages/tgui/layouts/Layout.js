/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { classes } from 'common/react';
import { computeBoxClassName, computeBoxProps } from '../components/Box';
import { addScrollableNode, removeScrollableNode } from '../events';
import { useBackend } from '../backend';

export const Layout = (props, context) => {
  const { className, theme = 'scp_terminal', children, ...rest } = props;
  // Global accessibility switch: the server sends the user's "TGUI Light
  // Mode" preference inside config with every update. When on, every
  // window renders with the light theme regardless of the theme a
  // program picked (Layout is the single point where the theme class
  // hits the DOM, so this covers Window/Pane/NtosWindow and all
  // interfaces).
  const { config } = useBackend(context);
  const lightMode = config?.light_mode;
  const effectiveTheme = lightMode ? 'scp_lightmode' : theme;
  document.documentElement.className = `theme-${effectiveTheme}`;
  // User "TGUI Font Color" preference: an inline CSS variable on the root
  // beats the theme stylesheets, so all theme text rules use
  // var(--tgui-font-color, <default>) and cascade automatically. Empty/
  // unset means "theme default" (remove the override).
  const fontColor = config?.font_color;
  if (fontColor) {
    document.documentElement.style.setProperty('--tgui-font-color', fontColor);
  } else {
    document.documentElement.style.removeProperty('--tgui-font-color');
  }

  return (
    <div className={'theme-' + effectiveTheme}>
      <div
        className={classes(['Layout', className, computeBoxClassName(rest)])}
        {...computeBoxProps(rest)}>
        {children}
      </div>
    </div>
  );
};

const LayoutContent = (props) => {
  const { className, scrollable, children, ...rest } = props;
  return (
    <div
      className={classes([
        'Layout__content',
        scrollable && 'Layout__content--scrollable',
        className,
        computeBoxClassName(rest),
      ])}
      {...computeBoxProps(rest)}>
      {children}
    </div>
  );
};

LayoutContent.defaultHooks = {
  onComponentDidMount: (node) => addScrollableNode(node),
  onComponentWillUnmount: (node) => removeScrollableNode(node),
};

Layout.Content = LayoutContent;
