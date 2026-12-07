package com.mxw.roles.controllers
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   
   public class JinChuFuBenRolesSpeedManager
   {
      
      public var jinChuFuBenCfgOk:Boolean;
      
      public var hjRightUpSpeedX:Number;
      
      public var hjRightUpSpeedY:Number;
      
      public var hjRightDownSpeedX:Number;
      
      public var hjUpSpeedX:Number;
      
      public var hjUpSpeedY:Number;
      
      public var jtUpSpeedX:Number;
      
      public var jtUpSpeedY:Number;
      
      public var jtDownSpeedX:Number;
      
      public var hjDownSpeedX:Number;
      
      public var hjDownSpeedY:Number;
      
      public var hjRightDownSpeedY:Number;
      
      public var jtDownSpeedY:Number;
      
      public var hjLeftUpSpeedX:Number;
      
      public var hjLeftUpSpeedY:Number;
      
      public var hjLeftDownSpeedX:Number;
      
      public var hjLeftDownSpeedY:Number;
      
      public function JinChuFuBenRolesSpeedManager()
      {
         super();
      }
      
      public static function getInstance() : JinChuFuBenRolesSpeedManager
      {
         return InstanceManager.createSingletonInstance(JinChuFuBenRolesSpeedManager);
      }
      
      public function loadSpeedConfig() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Object = null;
         if(this.jinChuFuBenCfgOk)
         {
            return;
         }
         this.jinChuFuBenCfgOk = false;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"JingSuFuBen");
         for(_loc2_ in _loc1_)
         {
            _loc3_ = ObjectAccessor.getFromObject(_loc1_,[_loc2_]);
            switch(String(_loc2_))
            {
               case "downHuoJianSpeed":
                  this.hjDownSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjDownSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "downJianTouSpeed":
                  this.jtDownSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.jtDownSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "leftDownHuoJianSpeed":
                  this.hjLeftDownSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjLeftDownSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "leftUpHuoJianSpeed":
                  this.hjLeftUpSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjLeftUpSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "rightDownHuoJianSpeed":
                  this.hjRightDownSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjRightDownSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "rightUpHuoJianSpeed":
                  this.hjRightUpSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjRightUpSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "upHuoJianSpeed":
                  this.hjUpSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.hjUpSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
                  break;
               case "upJianTouSpeed":
                  this.jtUpSpeedX = _loc3_.x.aspect * _loc3_.x.speed;
                  this.jtUpSpeedY = _loc3_.y.aspect * _loc3_.y.speed;
            }
         }
         this.jinChuFuBenCfgOk = true;
      }
   }
}

