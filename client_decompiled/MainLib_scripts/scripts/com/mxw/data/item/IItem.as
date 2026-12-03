package com.mxw.data.item
{
   import com.mxw.data.ISerializable;
   
   public interface IItem extends ISerializable
   {
      
      function get moneyType() : int;
      
      function set owner(param1:String) : void;
      
      function get crash() : int;
      
      function get position() : int;
      
      function get quantity() : int;
      
      function get uniqueId() : Number;
      
      function get itemId() : int;
      
      function get expiration() : int;
      
      function set position(param1:int) : void;
      
      function get owner() : String;
      
      function get canTrade() : int;
      
      function set quantity(param1:int) : void;
      
      function set uniqueId(param1:Number) : void;
      
      function get type() : int;
      
      function set itemId(param1:int) : void;
      
      function clone() : IItem;
      
      function get stoneLevel() : int;
   }
}

