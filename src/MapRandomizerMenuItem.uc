//**************************************************************
//  MapRandomizer.MapRandomizerMenuItem                        *
//-------------------------------------------------------------*
//                                                             *
//  Straightforward MOD menu addition for the MapRandomizer    *
//  setup window.                                              *
//                                                             *
//-------------------------------------------------------------*
//  (c) gweb@zen.co.uk 2000                                    *
//**************************************************************

class MapRandomizerMenuItem expands UMenuModMenuItem;

function Execute()
{
    //  Create the setup window
	MenuItem.Owner.Root.CreateWindow( class'MapRandomizerSetupWindow', 10, 10, 150, 100 );
}

defaultproperties
{
	MenuCaption="Map Randomizer..."
	MenuHelp="Set 'Use All My Maps' to get Map Randomizer to pick from all of your installed maps; otherwise, your map lists cycle at random"
}
