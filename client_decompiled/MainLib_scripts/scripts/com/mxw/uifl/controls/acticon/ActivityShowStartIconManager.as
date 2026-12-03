package com.mxw.uifl.controls.acticon
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.utils.setTimeout;
   
   public class ActivityShowStartIconManager
   {
      
      private var curChannel:int = -1;
      
      private var girdType:int = -1;
      
      private var mapId:int = -1;
      
      public var channeling:Boolean = false;
      
      public function ActivityShowStartIconManager()
      {
         super();
      }
      
      public static function getInstance() : ActivityShowStartIconManager
      {
         return InstanceManager.createSingletonInstance(ActivityShowStartIconManager);
      }
      
      private function showRenShuShiLianIcon(param1:int, param2:int) : void
      {
         var _loc3_:CueGirdIcon = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_SHILIAN_ZHAN,param1);
         if(_loc3_)
         {
            _loc3_.addEventListener(CueEventIcon.ZHAN_RENSHUSHILIAN,this.shiLianHandler,false,0,true);
            this.deleteIcon(_loc3_,param2);
         }
      }
      
      private function lingDangHandler(param1:CueEventIcon) : void
      {
         if(this.huoDongZhong())
         {
            return;
         }
         this.girdType = param1.data as int;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Huodong,"pvp_warfield");
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["0","channel"]) as int;
         this.mapId = ObjectAccessor.getFromObject(_loc2_,["0","mapid"]) as int;
         if(API.dataCenter.channelId != _loc3_)
         {
            this.requestChangeChannel(_loc3_);
         }
         else
         {
            this.moveToMap(this.mapId,param1.target as CueGirdIcon);
         }
      }
      
      private function showCaoZhiJianZhanIcon(param1:int, param2:int) : void
      {
         var _loc3_:CueGirdIcon = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_CAOZHIJIAN_ZHAN,param1);
         if(_loc3_)
         {
            _loc3_.addEventListener(CueEventIcon.ZHAN_CAOZHIJIAN,this.caoZhiJianHandler,false,0,true);
            this.deleteIcon(_loc3_,param2);
         }
      }
      
      private function moveToMap(param1:int, param2:CueGirdIcon) : void
      {
         this.channeling = false;
         API.client.requestMoveToMapPortal(param1,0,false,false);
         param2.removeFlash();
      }
      
      private function deleteIcon(param1:CueGirdIcon, param2:int) : void
      {
         if(param2 > 0)
         {
            setTimeout(param1.destroy,param2 * 1000);
         }
      }
      
      public function onFlyNotice(param1:int, param2:int) : void
      {
         switch(param1)
         {
            case 0:
               this.showCaoZhiJianZhanIcon(param1,param2);
               break;
            case 1:
               this.showLingDangZhanIcon(param1,param2);
               break;
            case 2:
               this.showRenShuShiLianIcon(param1,param2);
               break;
            case 3:
         }
      }
      
      public function changeChannelSuccess() : void
      {
         if(!this.channeling)
         {
            this.channeling = true;
         }
      }
      
      private function requestChangeChannel(param1:int) : void
      {
         this.curChannel = param1;
         API.ui.addNotice(CN.replaceString(LangUtil.get("HUODONGZHIGUAN_ICON_6_TIP"),param1));
      }
      
      private function caoZhiJianHandler(param1:CueEventIcon) : void
      {
         if(this.huoDongZhong())
         {
            return;
         }
         this.girdType = param1.data as int;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Huodong,"warfield");
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["0","channel"]) as int;
         this.mapId = ObjectAccessor.getFromObject(_loc2_,["0","mapid"]) as int;
         if(API.dataCenter.channelId != _loc3_)
         {
            this.requestChangeChannel(_loc3_);
         }
         else
         {
            this.moveToMap(this.mapId,param1.target as CueGirdIcon);
         }
      }
      
      public function huoDongZhong() : Boolean
      {
         if(API.map.data.id == this.mapId)
         {
            API.ui.addNotice(LangUtil.get("HUODONGZHIGUAN_ICON_5_TIP"));
            return true;
         }
         return false;
      }
      
      private function shiLianHandler(param1:CueEventIcon) : void
      {
         if(this.huoDongZhong())
         {
            return;
         }
         this.girdType = param1.data as int;
         var _loc2_:Object = ImgUtil.getImg(ImgType.Huodong,"monster");
         var _loc3_:int = ObjectAccessor.getFromObject(_loc2_,["8","channel"]) as int;
         this.mapId = ObjectAccessor.getFromObject(_loc2_,["8","maps","0"]) as int;
         if(API.dataCenter.channelId != _loc3_)
         {
            this.requestChangeChannel(_loc3_);
         }
         else
         {
            this.moveToMap(this.mapId,param1.target as CueGirdIcon);
         }
      }
      
      private function showLingDangZhanIcon(param1:int, param2:int) : void
      {
         var _loc3_:CueGirdIcon = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_LINGDANG_ZHAN,param1);
         if(_loc3_)
         {
            _loc3_.addEventListener(CueEventIcon.ZHAN_LINGDANG,this.lingDangHandler,false,0,true);
            this.deleteIcon(_loc3_,param2);
         }
      }
   }
}

