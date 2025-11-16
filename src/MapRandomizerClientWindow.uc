//**************************************************************
//  MapRandomizer.MapRandomizerClientWindow                    *
//-------------------------------------------------------------*
//                                                             *
//  The mutator's setup window.                                *
//                                                             *
//-------------------------------------------------------------*
//  (c) gweb@zen.co.uk 2000                                    *
//**************************************************************

class MapRandomizerClientWindow expands UWindowDialogClientWindow;

var UWindowSmallCloseButton             CloseButton;
var UWindowCheckBox                     RandomMaps;

function Created()
{
	Super.Created();

	RandomMaps = UWindowCheckBox( CreateControl( class'UWindowCheckBox', 10, 16, 110, 1 ) );
	RandomMaps.bChecked = class'MapRandomizer'.Default.RandomMaps;
	RandomMaps.SetText( "Use All My Maps" );
	RandomMaps.SetFont( F_Normal );
	RandomMaps.Align = TA_Left;

	CloseButton = UWindowSmallCloseButton( CreateControl( class'UWindowSmallCloseButton', WinWidth - 105, WinHeight - 20, 100, 15 ) );
}

function Resized()
{
	CloseButton.WinLeft = WinWidth - 105;
	CloseButton.WinTop = WinHeight - 20;
}

function Notify( UWindowDialogControl C, byte E )
{
    switch( E )
    {
    case DE_Change:
        switch( C )
        {
        case RandomMaps :
            class'MapRandomizer'.Default.RandomMaps = RandomMaps.bChecked;
            break;
		}
		class'MapRandomizer'.static.StaticSaveConfig();
		class'MapRandomizer'.SaveConfig();
	}
}

defaultproperties
{
}
