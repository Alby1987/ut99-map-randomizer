//**************************************************************
//  MapRandomizer.MapRandomizerSetupWindow                     *
//-------------------------------------------------------------*
//                                                             *
//  Creates the mutator's setup window.                        *
//                                                             *
//-------------------------------------------------------------*
//  (c) gweb@zen.co.uk 2000                                    *
//**************************************************************

class MapRandomizerSetupWindow expands UWindowFramedWindow;

function Created()
{
	Super.Created();
	SetSize( 175, 80 );
	WinLeft = (Root.WinWidth - WinWidth) / 2;
	WinTop = (Root.WinHeight - WinHeight) / 2;
}

defaultproperties
{
	ClientClass=Class'MapRandomizerClientWindow'
	WindowTitle="Map Randomizer Options"
}
