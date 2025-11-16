//**************************************************************
//  MapRandomizer.MapRandomizerMapList                         *
//-------------------------------------------------------------*
//                                                             *
//  Descendant of the MapList class that overrides GetNextMap  *
//  to support random map cycling and random map selection.    *
//                                                             *
//  Note that this is the release version; all support for     *
//  DebugLog() and DebugEvent() has been removed.              *
//                                                             *
//-------------------------------------------------------------*
//  (c) gweb@zen.co.uk 2000                                    *
//  Patched by Alby87 for 469c                                 *
//**************************************************************

class MapRandomizerMapList expands MapList config(MapRandomizer); 

//  SourceMaps[] must contain the same number of elements
//  as MapList::Maps[]
var config  string              SourceMaps[4096];
var config  class<MapList>      ClonedMapListType;
var config  string              MapPrefix;

//  Initialisation function to ensure all class members are set up correctly
function bool Initialise( bool p_bRandomMaps, DeathMatchPlus p_classGame )
{
    local bool      l_bResult;
    local bool      l_bSourceListMatches;
    local MapList   l_mlSource;
    
    //  Assume failure
    l_bResult = false;
    
    //  Initialise control member
    MapPrefix = "";
    
    //  Initialise the list as necessary
    if( p_classGame != None )
    {
        if( p_bRandomMaps )
        {
            ClonedMapListType = None;
            l_bResult = SetMapPrefix( p_classGame.MapPrefix );
        }
        else
        {
            //  If the copy of the source maplist matches the source maplist, it's
            //  safe to keep working with the existing random list. If not, the
            //  random list must be re-cloned.
            l_mlSource = spawn( p_classGame.MapListType );
            if( l_mlSource != None )
            {
                //  Check the source map list against the local copy
                l_bSourceListMatches = SourceMapListMatches( l_mlSource );
                l_mlSource.Destroy();

                if( ! l_bSourceListMatches )
                {
                    //  Copy the source map list and regenerate the random list
                    if( Clone( p_classGame.MapListType ) )
                        l_bResult = true;
                }
                else
                {
                    //  Save the cloned map list type and indicate success
                    ClonedMapListType = p_classGame.MapListType;
                    l_bResult = true;
                }
            }
        }
    }
        
    //  Save the results
    SaveConfig();
    
    return l_bResult;
}

//  Determines whether the source map list copy matches the map list passed
function bool SourceMapListMatches( MapList p_mlSource )
{
    local bool      l_bResult;
    local MapList   l_mlSource;
    local int       l_iIndex;
    
    //  Assume success
    l_bResult = true;
    
    //  Compare each member of the map arrays
    for( l_iIndex = 0 ; l_iIndex < ArrayCount( Maps ) ; l_iIndex++ )
    {
        if( ! (p_mlSource.Maps[ l_iIndex ] ~= SourceMaps[ l_iIndex ]) )
        {
            l_bResult = false;
            break;
        }
    }

    return l_bResult;
}

//  Copies the contents of a type of map list
function bool Clone( class<MapList> p_classSource )
{
    local bool    l_bResult;
    local int     l_i;
    local int     l_iMapIndex;
    local MapList l_mlSource;

    //  Assume failure and initialise
    l_bResult = False;
    ClonedMapListType = None;

    //  Spawn a copy of the source
    l_mlSource = spawn( p_classSource );
    if( l_mlSource != None )
    {
        //  Store the type of MapList being cloned
        ClonedMapListType = p_classSource;

        //  Make an exact copy of the source list
        for( l_i = 0 ; l_i < ArrayCount( Maps ) ; l_i++ )
        {
            SourceMaps[ l_i ] = l_mlSource.Maps[ l_i ];
        }

        //  Copy the maps configured within the source then ensure
        //  the rest of the list is clear
        l_iMapIndex = 0;
        for( l_i = 0 ; l_i < ArrayCount( Maps ) ; l_i++ )
        {
            if( l_mlSource.Maps[ l_i ] != "" )
            {
                Maps[ l_iMapIndex ] = l_mlSource.Maps[ l_i ];
                l_iMapIndex++;
            }
        }
        while( l_iMapIndex < ArrayCount( Maps ) )
        {
            Maps[ l_iMapIndex ] = "";
            l_iMapIndex++;
        }

        //  Copy the rest of the base class members and destroy the source copy
        MapNum = l_mlSource.MapNum;
        l_mlSource.Destroy();

        //  Indicate success
        l_bResult = True;
    }

    return l_bResult;
}

function bool SetMapPrefix( string p_strMapPrefix )
{
    local bool l_bResult;

    //  Store the map prefix
    MapPrefix = p_strMapPrefix;

    //  The game can go ahead if the map prefix isn't blank
    if( p_strMapPrefix != "" )
        l_bResult = true;

    return l_bResult;
}

function string GetRandomMap( string p_strCurrentMap )
{
    local string    l_strResult;
	local string    l_strAllMaps[ 256 ];
	local string    l_strFirstMap;
	local string    l_strNextMap;
	local string    l_strTestMap;
	local int       l_iMapsAvailable;
	local int       l_iIndex;
	
	//  Assume failure
	l_strResult = "";
	
    //	Find all available maps matching the game's prefix
	l_strFirstMap = GetMapName( MapPrefix, "", 0 );
	l_strNextMap = l_strFirstMap;
	l_iMapsAvailable = 0;
	while( (! (l_strFirstMap ~= l_strTestMap)) && (l_iMapsAvailable < ArrayCount( l_strAllMaps )) )
	{
		//	Add the map if it's not a tutorial level
		if( ! (Left( l_strNextMap, Len( l_strNextMap ) - 4) ~= (MapPrefix$"-tutorial")) )
		{
			l_strAllMaps[ l_iMapsAvailable ] = l_strNextMap;
			l_iMapsAvailable++;
		}

		l_strNextMap = GetMapName( MapPrefix, l_strNextMap, 1 );
		l_strTestMap = l_strNextMap;
	}

    //  Find a map that isn't the same as the current map
    l_strResult = UnrealMap( p_strCurrentMap );
    while( l_strResult == UnrealMap( p_strCurrentMap ) )
    {
        l_iIndex = Rand( l_iMapsAvailable );
        if( l_strAllMaps[ l_iIndex ] != "" )
            l_strResult = UnrealMap( l_strAllMaps[ l_iIndex ] );
    }    

	return l_strResult;
}

//  Overrides MapList::GetNextMap() so that random cycling can be implemented
function string GetNextMap()
{
    local string l_strCurrentMap;
    local string l_strResult;
    local int    l_iMapsAvailable;
    local int    l_iMapIndex;
    local int    l_iNextIndex;

    //  Get the current map
    l_strCurrentMap = GetCurrentMap();

    //  If a map prefix is set, then the next map should be a random map
    if( MapPrefix != "" )
    {
        l_strResult = GetRandomMap( l_strCurrentMap );
        Log( "MapRandomizer.GetNextMap(): random map selected is " $ l_strResult );
    }
    else
    {
        //  If there aren't any maps left, or there's only one and it's the same as the current
        //  map, then the user's custom map list must be re-cloned.
        l_iMapsAvailable = ConfiguredMaps();
        if( (l_iMapsAvailable == 0) || ( (l_iMapsAvailable == 1) && (MapIndex( l_strCurrentMap ) == 0)) )
        {
            Clone( ClonedMapListType );
            l_iMapsAvailable = ConfiguredMaps();
        }

        //  Determine the map index that should /not/ be selected
        if( l_strCurrentMap != "" )
        {
            //  Note that MapIndex is expected to return -1, since the current map won't be
            //  in the list. If MapIndex doesn't return -1, then either we were in the initial
            //  map chosen by the user/server, or the random list has been re-cloned. In
            //  that case, the index returned must not be chosen.
            l_iMapIndex = MapIndex( l_strCurrentMap );
        }
        else    
        {
            //  No current map ... the next map to use can be any map.
            l_iMapIndex = -1;
        }

        //  If there's only one map left, there's no point randomizing...
        if( l_iMapsAvailable == 1 )
        {
            l_iNextIndex = 0;
        }
        else
        {
            //  Determine a random map index which is different from
            //  the current index (if any)
            l_iNextIndex = l_iMapIndex;
            while( l_iNextIndex == l_iMapIndex )
            {
                l_iNextIndex = Rand( l_iMapsAvailable );
            }
        }

        //  Normalise the new map index and store the result
        l_iNextIndex = NormaliseIndex( l_iNextIndex, l_iMapsAvailable );
        l_strResult = Maps[ l_iNextIndex ];
        Log( "MapRandomizer.GetNextMap(): selected " $ l_strResult $ " from the map list" );

        //  Move all the remaining maps up one in the list
        for( l_iMapIndex = l_iNextIndex ; l_iMapIndex < (ArrayCount( Maps ) - 1) ; l_iMapIndex++ )
        {
            Maps[ l_iMapIndex ] = Maps[ l_iMapIndex + 1 ];
        }
        Maps[ (ArrayCount( Maps ) - 1) ] = "";

        //  Set the class map index and save self
        MapNum = l_iNextIndex;
        SaveConfig();
    }
    
    //  Return the map name
    return l_strResult;
}

//  Counts the number of maps configured (i.e. != "") within the map list
function int ConfiguredMaps()
{
    local int l_i;
    local int l_iResult;

    l_iResult = 0;
    for( l_i = 0 ; l_i < ArrayCount( Maps ) ; l_i++ )
    {
        if( Maps[ l_i ] != "" )
            l_iResult++;
    }

    return l_iResult;
}

//  Determines the name of the map currently playing
function string GetCurrentMap()
{
    local string l_strResult;

    l_strResult = GetURLMap();
    if( l_strResult != "" )
    {
        //  Ensure the map has the Unreal map file extension
        l_strResult = UnrealMap( l_strResult );
    }

    return l_strResult;
}

//  Finds the index of a map name in the Maps array
function int MapIndex( string p_strMap )
{
    local int l_i;
    local int l_iResult;

    l_iResult = -1;
    for( l_i = 0 ; l_i < ArrayCount( Maps ) ; l_i++ )
    {
        if( UnrealMap( Maps[ l_i ] ) ~= UnrealMap( p_strMap ) )
        {
            l_iResult = l_i;
            break;
        }
    }

    return l_iResult;
}

//  Normalises a number according to an arbitrating upper limit 
function int NormaliseIndex( int p_iIndex, int p_iArbitrator )
{
    local int l_iResult;

    l_iResult = p_iIndex;
    if( p_iArbitrator < 2 )
    {
        l_iResult = 0;
    }
    else
    {
        while( l_iResult < 0 )
        {
            l_iResult += p_iArbitrator;
        }
        while( l_iResult > (p_iArbitrator - 1) )
        {   
            l_iResult -= p_iArbitrator;
        }   
    }

    return l_iResult;
}

function string UnrealMap( string p_strMap )
{
    local string l_strResult;
    
    l_strResult = p_strMap;
    if( ! (Right( l_strResult, 4 ) ~= ".unr") )
        l_strResult = l_strResult $ ".unr";

    return l_strResult;
}

defaultproperties
{
	SourceMaps(0)="AS-HiSpeed.unr"
	SourceMaps(1)="AS-Frigate.unr"
	SourceMaps(2)="AS-Rook.unr"
	SourceMaps(3)="AS-Mazon.unr"
	SourceMaps(4)="AS-OceanFloor.unr"
	SourceMaps(5)="AS-Overlord.unr"
	SourceMaps(6)="AS-Guardia.unr"
	ClonedMapListType=Class'Botpack.ASMapList'
	Maps(0)="AS-HiSpeed.unr"
	Maps(1)="AS-Frigate.unr"
	Maps(2)="AS-Rook.unr"
	Maps(3)="AS-OceanFloor.unr"
	Maps(4)="AS-Overlord.unr"
	Maps(5)="AS-Guardia.unr"
	MapNum=3
}
