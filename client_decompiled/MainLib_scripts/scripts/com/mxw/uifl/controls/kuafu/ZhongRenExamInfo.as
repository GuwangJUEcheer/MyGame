package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class ZhongRenExamInfo
   {
      
      public var roundsBegin:Number;
      
      public var groupBegin:Number;
      
      public var signBegin:Number;
      
      public var revivalBegin:Number;
      
      public var roundRestMinutes:Number;
      
      public var preparationMiuntes:Number;
      
      public var fightMiuntes:Number;
      
      public function ZhongRenExamInfo()
      {
         super();
      }
      
      public static function getInstance() : ZhongRenExamInfo
      {
         return InstanceManager.createSingletonInstance(ZhongRenExamInfo);
      }
      
      public function getEndDate(param1:int = 0) : Date
      {
         var _loc2_:Number = NaN;
         var _loc3_:Date = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         _loc4_ = (this.fightMiuntes + this.preparationMiuntes) * 60 * 1000;
         _loc5_ = this.roundRestMinutes * 60 * 1000;
         switch(param1)
         {
            case 0:
               _loc3_ = new Date(this.groupBegin);
               break;
            case 1:
               _loc3_ = new Date(this.roundsBegin);
               break;
            case 2:
               _loc2_ = this.groupBegin + _loc4_;
               _loc3_ = new Date(_loc2_);
               break;
            case 3:
               _loc2_ = this.revivalBegin + _loc4_;
               _loc3_ = new Date(_loc2_);
               break;
            case 4:
               _loc2_ = this.roundsBegin + _loc4_;
               _loc3_ = new Date(_loc2_);
               break;
            case 5:
               _loc6_ = this.roundsBegin + _loc4_ * 2 + _loc5_;
               _loc3_ = new Date(_loc6_);
               break;
            case 6:
               _loc7_ = this.roundsBegin + _loc4_ * 3 + _loc5_ * 2;
               _loc3_ = new Date(_loc7_);
               break;
            case 7:
               _loc8_ = this.roundsBegin + _loc4_ * 4 + _loc5_ * 3;
               _loc3_ = new Date(_loc8_);
               break;
            case 8:
               _loc9_ = this.roundsBegin + _loc4_ * 5 + _loc5_ * 4;
               _loc3_ = new Date(_loc9_);
         }
         return _loc3_;
      }
      
      public function getStringTimeMilliseconds(param1:String) : Number
      {
         var _loc2_:Array = param1.split(" ");
         var _loc3_:Array = String(_loc2_[0]).split("-");
         var _loc4_:Array = String(_loc2_[1]).split(":");
         var _loc5_:int = int(_loc3_[0]);
         var _loc6_:int = int(_loc3_[1]) - 1;
         var _loc7_:int = int(_loc3_[2]);
         var _loc8_:int = int(_loc4_[0]);
         var _loc9_:int = int(_loc4_[1]);
         var _loc10_:int = int(_loc4_[2]);
         var _loc11_:Date = new Date(_loc5_,_loc6_,_loc7_,_loc8_,_loc9_,_loc10_);
         return _loc11_.getTime();
      }
      
      public function formatNum(param1:Number) : String
      {
         return param1 < 10 ? "0" + param1 : "" + param1;
      }
      
      public function getBeginDate(param1:int = 0) : Date
      {
         var _loc2_:Date = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         _loc3_ = (this.fightMiuntes + this.preparationMiuntes) * 60 * 1000;
         _loc4_ = this.roundRestMinutes * 60 * 1000;
         switch(param1)
         {
            case 0:
               _loc2_ = new Date(this.signBegin);
               break;
            case 1:
               _loc5_ = this.revivalBegin + _loc3_;
               _loc2_ = new Date(_loc5_);
               break;
            case 2:
               _loc2_ = new Date(this.groupBegin);
               break;
            case 3:
               _loc2_ = new Date(this.revivalBegin);
               break;
            case 4:
               _loc2_ = new Date(this.roundsBegin);
               break;
            case 5:
               _loc6_ = this.roundsBegin + _loc3_ + _loc4_;
               _loc2_ = new Date(_loc6_);
               break;
            case 6:
               _loc7_ = this.roundsBegin + _loc3_ * 2 + _loc4_ * 2;
               _loc2_ = new Date(_loc7_);
               break;
            case 7:
               _loc8_ = this.roundsBegin + _loc3_ * 3 + _loc4_ * 3;
               _loc2_ = new Date(_loc8_);
               break;
            case 8:
               _loc9_ = this.roundsBegin + _loc3_ * 4 + _loc4_ * 4;
               _loc2_ = new Date(_loc9_);
         }
         return _loc2_;
      }
      
      public function getStringTime(param1:Number, param2:Boolean = false) : String
      {
         var _loc10_:String = null;
         var _loc3_:Date = new Date(param1);
         var _loc4_:int = _loc3_.fullYear;
         var _loc5_:String = _loc3_.month < 9 ? "0" + (_loc3_.month + 1) : "" + (_loc3_.month + 1);
         var _loc6_:String = _loc3_.date < 10 ? "0" + _loc3_.date : "" + _loc3_.date;
         var _loc7_:String = _loc3_.hours < 10 ? "0" + _loc3_.hours : "" + _loc3_.hours;
         var _loc8_:String = _loc3_.minutes < 10 ? "0" + _loc3_.minutes : "" + _loc3_.minutes;
         var _loc9_:String = _loc3_.seconds < 10 ? "0" + _loc3_.seconds : "" + _loc3_.seconds;
         if(param2)
         {
            _loc10_ = _loc4_ + "-" + _loc5_ + "-" + _loc6_ + " " + _loc7_ + ":" + _loc8_ + ":" + _loc9_;
         }
         else
         {
            _loc10_ = _loc5_ + "-" + _loc6_ + " " + _loc7_ + ":" + _loc8_;
         }
         return _loc10_;
      }
      
      public function getStringTime2(param1:Number) : String
      {
         var _loc8_:String = null;
         var _loc2_:Date = new Date(param1);
         var _loc3_:int = _loc2_.fullYear;
         var _loc4_:String = _loc2_.month < 9 ? "0" + (_loc2_.month + 1) : "" + (_loc2_.month + 1);
         var _loc5_:String = _loc2_.date < 10 ? "0" + _loc2_.date : "" + _loc2_.date;
         var _loc6_:String = _loc2_.hours < 10 ? "0" + _loc2_.hours : "" + _loc2_.hours;
         var _loc7_:String = _loc2_.minutes < 10 ? "0" + _loc2_.minutes : "" + _loc2_.minutes;
         return _loc3_ + "-" + _loc4_ + "-" + _loc5_ + " " + _loc6_ + ":" + _loc7_;
      }
   }
}

