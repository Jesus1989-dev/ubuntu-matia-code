/*---------------------------------------------------------------------------------------------
 *  Copyright (c) Microsoft Corporation. All rights reserved.
 *  Licensed under the MIT License. See License.txt in the project root for license information.
 *--------------------------------------------------------------------------------------------*/

import { Registry } from '../../../../platform/registry/common/platform.js';
import { Extensions as ConfigurationExtensions, IConfigurationRegistry } from '../../../../platform/configuration/common/configurationRegistry.js';
import { ThemeSettings } from '../../../services/themes/common/workbenchThemeService.js';

/**
 * Purple of the MATIA logo, as defined in the MATIA identity guidelines.
 */
const MATIA_PURPLE = '#6a3fd6';

/**
 * Theme colors that draw the borders between the sections of the workbench.
 * They default to the MATIA purple in every theme; users can still override
 * any of them through `workbench.colorCustomizations`.
 */
const MATIA_SECTION_BORDER_COLORS = [
	'titleBar.border',
	'activityBar.border',
	'sideBar.border',
	'sideBarTitle.border',
	'sideBarSectionHeader.border',
	'editorGroup.border',
	'editorGroupHeader.border',
	'panel.border',
	'panelSection.border',
	'panelSectionHeader.border',
	'statusBar.border',
	'statusBar.noFolderBorder',
	'statusBar.debuggingBorder',
	// Floating panel cards of the modern layout
	'surface.border',
	'modernSideBar.border',
	'modernPanel.border',
	'modernActivityBar.border',
];

Registry.as<IConfigurationRegistry>(ConfigurationExtensions.Configuration).registerDefaultConfigurations([{
	overrides: {
		[ThemeSettings.COLOR_CUSTOMIZATIONS]: Object.fromEntries(MATIA_SECTION_BORDER_COLORS.map(color => [color, MATIA_PURPLE]))
	}
}]);
