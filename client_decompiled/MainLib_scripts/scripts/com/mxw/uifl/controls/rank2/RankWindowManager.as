package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.paihang.PaiHangInfo;
   
   public class RankWindowManager
   {
      
      public var currClickCellInfo:PaiHangInfo;
      
      public var clickRankList:Boolean = false;
      
      public var rankData:Array = [];
      
      public function RankWindowManager()
      {
         super();
      }
      
      public static function getInstance() : RankWindowManager
      {
         return InstanceManager.createSingletonInstance(RankWindowManager);
      }
      
      public function requestPaiHangList(param1:int, param2:Boolean) : void
      {
         API.client.requestPaiHangSearch(param1,param2);
      }
      
      public function clickOneCharList(param1:int) : void
      {
         this.rankEquip.removeCharData();
         this.rankWindow2.removeOrSetTitle();
         API.client.requestCharSimpleInfo(param1);
      }
      
      public function get rankEquip() : RankEquipPane2
      {
         if(API.ui.content.rankWindow2.rankEquip)
         {
            return API.ui.content.rankWindow2.rankEquip;
         }
         return null;
      }
      
      public function get rankList() : RankListPane2
      {
         if(API.ui.content.rankWindow2.rankList)
         {
            return API.ui.content.rankWindow2.rankList;
         }
         return null;
      }
      
      public function onPetInfo(param1:Object) : void
      {
         this.rankPet.onPetInfo(param1);
         if(param1.charId != -1 && this.clickRankList)
         {
            this.rankList.showPopMenu();
         }
      }
      
      public function onCharSimpleInfo(param1:CharacterSimpleInfo) : void
      {
         this.rankEquip.onCharSimpleInfo(param1);
         if(param1.cid != -1 && this.clickRankList)
         {
            this.rankList.showPopMenu();
         }
      }
      
      public function get rankWindow2() : RankWindow2
      {
         if(API.ui.content.rankWindow2)
         {
            return API.ui.content.rankWindow2;
         }
         return null;
      }
      
      public function onPaiHang_searchResult(param1:int, param2:Boolean, param3:int, param4:Array) : void
      {
         if(this.rankWindow2)
         {
            this.rankWindow2.setData(param1,param2,param4);
         }
      }
      
      public function get rankPet() : RankPetPane2
      {
         if(API.ui.content.rankWindow2.rankPet)
         {
            return API.ui.content.rankWindow2.rankPet;
         }
         return null;
      }
      
      public function getRankEtcData() : void
      {
         var _loc3_:Object = null;
         var _loc4_:RankWindowEtcInfo = null;
         var _loc5_:Object = null;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         if(this.rankData.length > 0)
         {
            return;
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"PaiHangBang");
         if(!_loc1_)
         {
            return;
         }
         var _loc2_:uint = 0;
         _loc6_ = [];
         for(_loc7_ in _loc1_)
         {
            _loc6_.push(_loc7_);
         }
         _loc6_.sort(Array.NUMERIC);
         for each(_loc7_ in _loc6_)
         {
            _loc3_ = _loc1_[_loc7_];
            _loc4_ = new RankWindowEtcInfo();
            _loc4_.rankMenuId = int(_loc7_);
            _loc4_.iconLink = _loc3_.iconLink;
            _loc4_.name = _loc3_.name;
            for each(_loc5_ in _loc3_.req)
            {
               _loc4_.rep.push(_loc5_);
            }
            _loc4_.showType = _loc3_.showType;
            _loc4_.title = _loc3_.title;
            _loc4_.valueName = _loc3_.valueName;
            _loc4_.valueType = _loc3_.valueType;
            _loc4_.descs.push(_loc3_.desc);
            if(_loc3_.hasOwnProperty("tongDesc"))
            {
               _loc4_.descs.push(_loc3_.tongDesc);
            }
            if(_loc3_.hasOwnProperty("valueMin"))
            {
               _loc4_.valueMin = _loc3_.valueMin;
            }
            this.rankData.push(_loc4_);
            _loc2_++;
         }
      }
      
      public function clickOnePetList(param1:int, param2:Number) : void
      {
         this.rankPet.removeData();
         this.rankWindow2.removeOrSetTitle();
         API.client.requestForeignPetInfo(param1,param2);
      }
   }
}

