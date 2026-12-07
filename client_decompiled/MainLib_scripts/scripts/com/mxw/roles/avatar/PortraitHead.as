package com.mxw.roles.avatar
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.MovieClip;
   
   public class PortraitHead extends MovieClip implements ITick
   {
      
      public static const TYPE_CHAR:int = 1;
      
      public static const TYPE_NPC:int = 2;
      
      public static const TYPE_MONSTER:int = 3;
      
      public static const TYPE_PET:int = 4;
      
      public static const TYPE_FLAG:int = 5;
      
      public static const TYPE_TABLE:int = 6;
      
      private var _addToLoad:Boolean;
      
      private var _origin:Object;
      
      private var _addToTick:Boolean;
      
      private var bmp:Bitmap;
      
      private var _useOrigin:Boolean;
      
      private var _value:Object;
      
      private var _type:int;
      
      private var _skinobj:Object = null;
      
      private var _skin:int;
      
      private var _h:int;
      
      private var bmd:BitmapData;
      
      private var _w:int;
      
      public function PortraitHead(param1:Boolean = true, param2:int = -1, param3:int = -1, param4:int = 1)
      {
         super();
         this._useOrigin = param1;
         this._w = param2;
         this._h = param3;
         this._type = param4;
         this.bmp = new Bitmap();
         addChild(this.bmp);
      }
      
      private function addtick() : void
      {
         if(!this._addToTick && this._skinobj != null)
         {
            API.customHander.addTick(this);
            this._addToTick = true;
         }
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         this.bmd = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(this._value,["className"]));
         if(this.bmd)
         {
            this.bmp.bitmapData = this.bmd;
            if(this._useOrigin)
            {
               this.bmp.x = -this._origin.x;
               this.bmp.y = -this._origin.y;
            }
            else
            {
               this.bmp.x = this.bmp.y = 0;
            }
            if(this._w != -1 && this._h != -1)
            {
               _loc2_ = this._w / this.bmp.width;
               _loc3_ = this._h / this.bmp.height;
               _loc4_ = Math.min(_loc2_,_loc3_);
               this.bmp.width *= _loc4_;
               this.bmp.height *= _loc4_;
               this.bmp.x *= _loc4_;
               this.bmp.y *= _loc4_;
            }
            API.customHander.removeTick(this);
            this._addToTick = false;
         }
         else if(!this._addToLoad)
         {
            this._addToLoad = true;
            SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(this._value,"swfName")));
         }
      }
      
      private function oncompleteDatNpcSkin(param1:DatManagerEvent) : void
      {
         var _loc2_:Object = null;
         if(param1.datType != ImgType.Npc)
         {
            return;
         }
         _loc2_ = PicTool.getNPCObject(this._skin);
         if(_loc2_ != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatNpcSkin);
            this._value = ObjectAccessor.getFromObject(_loc2_,["info","portrait","value"]);
            this._origin = ObjectAccessor.getFromObject(_loc2_,["info","portrait","origin"]);
            this.addtick();
         }
      }
      
      public function set skin(param1:int) : void
      {
         this._skin = param1;
         switch(this._type)
         {
            case TYPE_CHAR:
               this._skinobj = ImgUtil.getImg(ImgType.M_Char,param1);
               this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
               this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
               break;
            case TYPE_NPC:
               this._skinobj = PicTool.getNPCObject(param1);
               if(this._skinobj != null)
               {
                  this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
                  this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
               }
               else
               {
                  DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatNpcSkin);
               }
               break;
            case TYPE_MONSTER:
               this._skinobj = PicTool.getMonsterObject(param1);
               if(this._skinobj != null)
               {
                  this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
                  this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
               }
               else
               {
                  DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatMobSkin);
               }
               break;
            case TYPE_FLAG:
               this._skinobj = ImgUtil.getImg(ImgType.BangHui,param1);
               this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
               this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
               break;
            case TYPE_PET:
               this._skinobj = PicTool.getPetObject(param1);
               this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
               this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
               break;
            case TYPE_TABLE:
               this._skinobj = ImgUtil.getImg(ImgType.Marry,param1);
               this._value = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","value"]);
               this._origin = ObjectAccessor.getFromObject(this._skinobj,["info","portrait","origin"]);
         }
         this.addtick();
      }
      
      public function get skin() : int
      {
         return this.skin;
      }
      
      private function oncompleteDatMobSkin(param1:DatManagerEvent) : void
      {
         var _loc2_:Object = null;
         if(param1.datType != ImgType.Mob)
         {
            return;
         }
         _loc2_ = PicTool.getMonsterObject(this._skin);
         if(_loc2_ != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatMobSkin);
            this._value = ObjectAccessor.getFromObject(_loc2_,["info","portrait","value"]);
            this._origin = ObjectAccessor.getFromObject(_loc2_,["info","portrait","origin"]);
            this.addtick();
         }
      }
   }
}

