package com.mxw.common.gameCommon.managers
{
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   
   public class DatManager extends EventDispatcher
   {
      
      private var loadItemArray:Array = [];
      
      public var aryDatLoading:Array = [];
      
      private var totalDat:Boolean = true;
      
      private var hasPreLoad:Boolean = false;
      
      private var aryPreLoaded:Array = [];
      
      public function DatManager()
      {
         super();
      }
      
      public static function getInstance() : DatManager
      {
         return InstanceManager.createSingletonInstance(DatManager);
      }
      
      public function preLoadItemDat() : void
      {
         if(!this.hasPreLoad && !this.totalDat)
         {
            this.hasPreLoad = true;
            this.loadDat("Item_ZhuangBei");
            this.loadDat("Item_XiaoHao");
            this.loadDat("Item_JiNengShu");
            this.loadDat("Item_JiNengCanJuan");
            this.loadDat("Item_LiBao");
            this.loadDat("Item_RenWuWuPin");
            this.loadDat("Item_CaiLiao");
            this.loadDat("Item_BaoShi");
            this.loadDat("Item_TeShuWuPin");
            this.loadDat("Item_FuZhuWuPin");
         }
      }
      
      private function dispatchevent(param1:String, param2:String) : void
      {
         var _loc3_:DatManagerEvent = new DatManagerEvent(DatManagerEvent.DATCOMPLETE);
         _loc3_.datType = param1;
         _loc3_.id = param2;
         dispatchEvent(_loc3_);
      }
      
      private function onOneLoadItemError(param1:Event) : void
      {
         var _loc2_:DatLoadItem = param1.currentTarget as DatLoadItem;
         _loc2_.removeEventListener(Event.COMPLETE,this.oncompleteOneLoadItem);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onOneLoadItemError);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onOneLoadItemError);
         var _loc3_:int = this.loadItemArray.indexOf(_loc2_);
         if(_loc3_ != -1)
         {
            this.loadItemArray.splice(_loc3_,1);
         }
      }
      
      private function oncompleteOneLoadItem(param1:Event) : void
      {
         var _loc2_:DatLoadItem = param1.currentTarget as DatLoadItem;
         _loc2_.removeEventListener(Event.COMPLETE,this.oncompleteOneLoadItem);
         _loc2_.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onOneLoadItemError);
         _loc2_.removeEventListener(IOErrorEvent.IO_ERROR,this.onOneLoadItemError);
         this.handleComplete(_loc2_.datStr);
         var _loc3_:int = this.loadItemArray.indexOf(_loc2_);
         if(_loc3_ != -1)
         {
            this.loadItemArray.splice(_loc3_,1);
         }
      }
      
      public function isDatLoading(param1:String) : Boolean
      {
         var _loc3_:DatLoadItem = null;
         if(this.aryDatLoading.indexOf(param1) != -1)
         {
            return true;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this.loadItemArray.length)
         {
            _loc3_ = this.loadItemArray[_loc2_];
            if(_loc3_.datStr == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function hasPreItemLoaded(param1:String) : Boolean
      {
         if(this.totalDat)
         {
            return true;
         }
         return this.aryPreLoaded.indexOf(param1) != -1;
      }
      
      public function loadDat(param1:String) : void
      {
         if(this.isDatLoading(param1))
         {
            return;
         }
         this.aryDatLoading.push(param1);
      }
      
      public function hasAllPreItemLoaded() : Boolean
      {
         if(this.totalDat)
         {
            return true;
         }
         return this.aryPreLoaded.length >= 10;
      }
      
      private function handleComplete(param1:String) : void
      {
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc2_:Array = param1.split("_");
         var _loc3_:String = _loc2_[0];
         _loc4_ = _loc2_[1];
         switch(_loc3_)
         {
            case ImgType.Mob:
               _loc5_ = PicTool.getMonsterObject(parseInt(_loc4_));
               if(_loc5_)
               {
                  this.dispatchevent(_loc3_,_loc4_);
               }
               break;
            case ImgType.Npc:
               _loc6_ = PicTool.getNPCObject(parseInt(_loc4_));
               if(_loc6_)
               {
                  this.dispatchevent(_loc3_,_loc4_);
               }
               break;
            case ImgType.Quest:
               this.dispatchevent(_loc3_,_loc4_);
               break;
            case "Item":
               if(this.aryPreLoaded.indexOf(_loc4_) == -1)
               {
                  this.aryPreLoaded.push(_loc4_);
               }
               this.dispatchevent(_loc3_,_loc4_);
         }
      }
      
      public function checkAndLoadFirstNow() : void
      {
         var _loc1_:DatLoadItem = null;
         if(this.loadItemArray.length < 5 && this.aryDatLoading.length > 0)
         {
            _loc1_ = new DatLoadItem(this.aryDatLoading[0]);
            _loc1_.addEventListener(Event.COMPLETE,this.oncompleteOneLoadItem);
            _loc1_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onOneLoadItemError);
            _loc1_.addEventListener(IOErrorEvent.IO_ERROR,this.onOneLoadItemError);
            _loc1_.load();
            this.loadItemArray.push(_loc1_);
            this.aryDatLoading.shift();
         }
      }
      
      public function tick() : void
      {
         this.checkAndLoadFirstNow();
      }
   }
}

