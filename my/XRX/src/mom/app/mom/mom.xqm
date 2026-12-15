xquery version "3.0";

module namespace mom="http://www.monasterium.net/NS/mom";

declare namespace xrx="http://www.monasterium.net/NS/xrx";
declare namespace cei="http://www.monasterium.net/NS/cei";
declare namespace ead="urn:isbn:1-931666-22-9";
declare namespace eag="http://www.archivgut-online.de/eag";

import module namespace metadata="http://www.monasterium.net/NS/metadata"
    at "../metadata/metadata.xqm";

(: The counts are cached as a string, because a cached node keeps the query
   that built it in memory. :)
declare function mom:statistics() as element(xrx:statistics) {
    let $names := ('timestamp', 'archives', 'fonds', 'collections', 'charters', 'graphics')
    let $cached := tokenize(string(cache:get('statistics', 'portal')), ' ')
    let $values :=
        if (count($cached) = count($names) and $cached[1] castable as xs:integer
            and datetime:timestamp(current-dateTime()) - xs:integer($cached[1]) le 86400000) then $cached
        else
            let $metadata-archive-collection := metadata:base-collection('archive', 'public')
            let $metadata-fond-collection := metadata:base-collection('fond', 'public')
            let $metadata-collection-collection := metadata:base-collection('collection', 'public')
            let $metadata-charter-collection := metadata:base-collection('charter', 'public')
            let $values := (
                string(datetime:timestamp(current-dateTime())),
                string(count($metadata-archive-collection[.//eag:eag])),
                string(count($metadata-fond-collection[.//ead:ead])),
                string(count($metadata-collection-collection[.//cei:cei])),
                string(count($metadata-charter-collection)),
                string(count($metadata-charter-collection//cei:graphic/@url))
            )
            let $put := cache:put('statistics', 'portal', string-join($values, ' '))
            return $values
    return
    <xrx:statistics>{
        for $name at $pos in $names
        return <xrx:param name="{ $name }">{ $values[$pos] }</xrx:param>
    }</xrx:statistics>
};