package com.mxw.net.client
{
   import com.mxw.net.client.handlers.channel.AllInOneProcessor;
   import com.mxw.net.client.handlers.channel.AnQiProcessor;
   import com.mxw.net.client.handlers.channel.AuctionProcessor;
   import com.mxw.net.client.handlers.channel.BanghuiBossProcessor;
   import com.mxw.net.client.handlers.channel.BanghuiProcessor;
   import com.mxw.net.client.handlers.channel.BaoXiangProcessor;
   import com.mxw.net.client.handlers.channel.BuddyProcessor;
   import com.mxw.net.client.handlers.channel.BuffHeChengProcessor;
   import com.mxw.net.client.handlers.channel.ByakuganProcessor;
   import com.mxw.net.client.handlers.channel.CardProcessor;
   import com.mxw.net.client.handlers.channel.CashShopProcessor;
   import com.mxw.net.client.handlers.channel.ChatProcessor;
   import com.mxw.net.client.handlers.channel.ChengJiuProcessor;
   import com.mxw.net.client.handlers.channel.ChunjieHuodongProcessor;
   import com.mxw.net.client.handlers.channel.CopyProcessor;
   import com.mxw.net.client.handlers.channel.EventProcessor;
   import com.mxw.net.client.handlers.channel.ExchangeProcessor;
   import com.mxw.net.client.handlers.channel.EyeMasteryProcessor;
   import com.mxw.net.client.handlers.channel.FlyNoticeProcessor;
   import com.mxw.net.client.handlers.channel.FriendProcessor;
   import com.mxw.net.client.handlers.channel.FudaiProcessor;
   import com.mxw.net.client.handlers.channel.GiftProcessor;
   import com.mxw.net.client.handlers.channel.GloblePaihangProcessor;
   import com.mxw.net.client.handlers.channel.HangProcessor;
   import com.mxw.net.client.handlers.channel.HealProcessor;
   import com.mxw.net.client.handlers.channel.HeroProcessor;
   import com.mxw.net.client.handlers.channel.HokageCollectionProcessor;
   import com.mxw.net.client.handlers.channel.HuodongActionProcessor;
   import com.mxw.net.client.handlers.channel.HuoyueduProcessor;
   import com.mxw.net.client.handlers.channel.InventoryProcessor;
   import com.mxw.net.client.handlers.channel.ItemChangeProcessor;
   import com.mxw.net.client.handlers.channel.ItemEffectProcessor;
   import com.mxw.net.client.handlers.channel.JieYinProcessor;
   import com.mxw.net.client.handlers.channel.LianzhanProcessor;
   import com.mxw.net.client.handlers.channel.LingEquipProcessor;
   import com.mxw.net.client.handlers.channel.LocalPkProcessor;
   import com.mxw.net.client.handlers.channel.LunHuiYanProcessor;
   import com.mxw.net.client.handlers.channel.MaiProcessor;
   import com.mxw.net.client.handlers.channel.MapFlagProcessor;
   import com.mxw.net.client.handlers.channel.MessengerProcessor;
   import com.mxw.net.client.handlers.channel.MoneySellProcessor;
   import com.mxw.net.client.handlers.channel.MuyeBattleProcessor;
   import com.mxw.net.client.handlers.channel.MuyeVsXiaoProcessor;
   import com.mxw.net.client.handlers.channel.NPCShopProcessor;
   import com.mxw.net.client.handlers.channel.NPCTalkProcessor;
   import com.mxw.net.client.handlers.channel.Ninja3v3Processor;
   import com.mxw.net.client.handlers.channel.OpenPvpProcessor;
   import com.mxw.net.client.handlers.channel.PaiHangProcessor;
   import com.mxw.net.client.handlers.channel.PartyProcessor;
   import com.mxw.net.client.handlers.channel.PetProcessor;
   import com.mxw.net.client.handlers.channel.PkProcessor;
   import com.mxw.net.client.handlers.channel.PveActionProcessor;
   import com.mxw.net.client.handlers.channel.QuestProcessor;
   import com.mxw.net.client.handlers.channel.ReactorProcessor;
   import com.mxw.net.client.handlers.channel.RenJuProcessor;
   import com.mxw.net.client.handlers.channel.ReturnActivityProcessor;
   import com.mxw.net.client.handlers.channel.RouQuanProcessor;
   import com.mxw.net.client.handlers.channel.SageProcessor;
   import com.mxw.net.client.handlers.channel.SecondLevelPasswordProcessor;
   import com.mxw.net.client.handlers.channel.SkillChangeProcessor;
   import com.mxw.net.client.handlers.channel.SpiritProcessor;
   import com.mxw.net.client.handlers.channel.StallProcessor;
   import com.mxw.net.client.handlers.channel.StorageProcessor;
   import com.mxw.net.client.handlers.channel.SwordProcessor;
   import com.mxw.net.client.handlers.channel.SystemBuffProcessor;
   import com.mxw.net.client.handlers.channel.TradeProcessor;
   import com.mxw.net.client.handlers.channel.TutorProcessor;
   import com.mxw.net.client.handlers.channel.UseCashItemProcessor;
   import com.mxw.net.client.handlers.channel.War3V3CountDownProcessor;
   import com.mxw.net.client.handlers.channel.War3V3FlagOccupationProcessor;
   import com.mxw.net.client.handlers.channel.War3V3PanelProcessor;
   import com.mxw.net.client.handlers.channel.War3V3SomeoneLeaveMatchingProcessor;
   import com.mxw.net.client.handlers.channel.War3V3StartInfoProcessor;
   import com.mxw.net.client.handlers.channel.War3V3StaticsDuringWarProcessor;
   import com.mxw.net.client.handlers.channel.War3V3StaticsEndWarProcessor;
   import com.mxw.net.client.handlers.channel.WarBagProcessor;
   import com.mxw.net.client.handlers.channel.WarFlagProcessor;
   import com.mxw.net.client.handlers.channel.WarPanelProcessor;
   import com.mxw.net.client.handlers.channel.WarWorldcupProcessor;
   import com.mxw.net.client.handlers.channel.XielunyanProcessor;
   import com.mxw.net.client.handlers.channel.ZhongQiuHuodongProcessor;
   import flash.utils.ByteArray;
   
   public class ChannelClient extends BaseClient
   {
      
      private var chengjiuProcessor_:ChengJiuProcessor = new ChengJiuProcessor();
      
      private var healProcessor_:HealProcessor = new HealProcessor();
      
      private var rouquanProcessor_:RouQuanProcessor = new RouQuanProcessor();
      
      private var hangProcessor_:HangProcessor = new HangProcessor();
      
      private var baoxiangProcessor_:BaoXiangProcessor = new BaoXiangProcessor();
      
      private var warBagProcessor_:WarBagProcessor = new WarBagProcessor();
      
      private var huodongProcessor_:HuodongActionProcessor = new HuodongActionProcessor();
      
      private var banghuiBossProcessor_:BanghuiBossProcessor = new BanghuiBossProcessor();
      
      private var eventProcessor_:EventProcessor = new EventProcessor();
      
      private var fudaiProcessor_:FudaiProcessor = new FudaiProcessor();
      
      private var skillChangeProcessor_:SkillChangeProcessor = new SkillChangeProcessor();
      
      private var pkProcessor_:PkProcessor = new PkProcessor();
      
      private var exchangeprocessor_:ExchangeProcessor = new ExchangeProcessor();
      
      private var buffHeChengProcessor_:BuffHeChengProcessor = new BuffHeChengProcessor();
      
      private var allInOne_:AllInOneProcessor = new AllInOneProcessor();
      
      private var inventoryProcessor_:InventoryProcessor = new InventoryProcessor();
      
      private var chunjieHuodongProcessor_:ChunjieHuodongProcessor = new ChunjieHuodongProcessor();
      
      private var petProcessor_:PetProcessor = new PetProcessor();
      
      private var questProcessor_:QuestProcessor = new QuestProcessor();
      
      private var tradeProcessor_:TradeProcessor = new TradeProcessor();
      
      private var pveProcessor_:PveActionProcessor = new PveActionProcessor();
      
      private var war3V3StaticsDuringWarProcessor_:War3V3StaticsDuringWarProcessor = new War3V3StaticsDuringWarProcessor();
      
      private var secondLevelPasswordProcessor_:SecondLevelPasswordProcessor = new SecondLevelPasswordProcessor();
      
      private var flagProcessor_:MapFlagProcessor = new MapFlagProcessor();
      
      private var war3V3StaticsEndWarProcessor_:War3V3StaticsEndWarProcessor = new War3V3StaticsEndWarProcessor();
      
      private var lingEquipKaiGuang_:LingEquipProcessor = new LingEquipProcessor();
      
      private var renJuProcessor_:RenJuProcessor = new RenJuProcessor();
      
      private var openPvpProcessor_:OpenPvpProcessor = new OpenPvpProcessor();
      
      private var paihangProcessor_:PaiHangProcessor = new PaiHangProcessor();
      
      private var xieLunYanProcessor_:XielunyanProcessor = new XielunyanProcessor();
      
      private var jieyinProcessor_:JieYinProcessor = new JieYinProcessor();
      
      private var sysbuffProcessor_:SystemBuffProcessor = new SystemBuffProcessor();
      
      private var cpyProcessor_:CopyProcessor = new CopyProcessor();
      
      private var spiritProcessor_:SpiritProcessor = new SpiritProcessor();
      
      private var npcShopProcessor_:NPCShopProcessor = new NPCShopProcessor();
      
      private var storageProcessor_:StorageProcessor = new StorageProcessor();
      
      private var banghuiProcessor_:BanghuiProcessor = new BanghuiProcessor();
      
      private var anqiProcessor_:AnQiProcessor = new AnQiProcessor();
      
      private var itemChangeProcessor_:ItemChangeProcessor = new ItemChangeProcessor();
      
      private var war3V3StartInfoProcessor_:War3V3StartInfoProcessor = new War3V3StartInfoProcessor();
      
      private var npcTalkProcessor_:NPCTalkProcessor = new NPCTalkProcessor();
      
      private var warPanelProcessor_:WarPanelProcessor = new WarPanelProcessor();
      
      private var lianzhanProcessor_:LianzhanProcessor = new LianzhanProcessor();
      
      private var cardProcessor_:CardProcessor = new CardProcessor();
      
      private var maiProcessor_:MaiProcessor = new MaiProcessor();
      
      private var muyeVsXiaoProcessor_:MuyeVsXiaoProcessor = new MuyeVsXiaoProcessor();
      
      private var ninja3v3Processor_:Ninja3v3Processor = new Ninja3v3Processor();
      
      private var friendProcessor_:FriendProcessor = new FriendProcessor();
      
      private var reactorProcessor_:ReactorProcessor = new ReactorProcessor();
      
      private var giftProcessor_:GiftProcessor = new GiftProcessor();
      
      private var buddyProcessor_:BuddyProcessor = new BuddyProcessor();
      
      private var useCashItemProcessor_:UseCashItemProcessor = new UseCashItemProcessor();
      
      private var messengerProcessor_:MessengerProcessor = new MessengerProcessor();
      
      private var localPkProcessor_:LocalPkProcessor = new LocalPkProcessor();
      
      private var chatProcessor_:ChatProcessor = new ChatProcessor();
      
      private var huoyueduProcessor_:HuoyueduProcessor = new HuoyueduProcessor();
      
      private var partyProcessor_:PartyProcessor = new PartyProcessor();
      
      private var flyNoticeProcessor_:FlyNoticeProcessor = new FlyNoticeProcessor();
      
      private var war3V3FlagOccupationProcessor_:War3V3FlagOccupationProcessor = new War3V3FlagOccupationProcessor();
      
      private var lunhuiyanProcessor_:LunHuiYanProcessor = new LunHuiYanProcessor();
      
      private var heroProcessor_:HeroProcessor = new HeroProcessor();
      
      private var hokageCollectionProcessor_:HokageCollectionProcessor = new HokageCollectionProcessor();
      
      private var warFlagProcessor_:WarFlagProcessor = new WarFlagProcessor();
      
      private var warWorldcupProcessor_:WarWorldcupProcessor = new WarWorldcupProcessor();
      
      private var itemEffectProcessor_:ItemEffectProcessor = new ItemEffectProcessor();
      
      private var cashShopProcessor_:CashShopProcessor = new CashShopProcessor();
      
      private var muyeBattleProcessor_:MuyeBattleProcessor = new MuyeBattleProcessor();
      
      private var globlePaihangProcess_:GloblePaihangProcessor = new GloblePaihangProcessor();
      
      private var returnActivityProcessor_:ReturnActivityProcessor = new ReturnActivityProcessor();
      
      private var stallProcessor_:StallProcessor = new StallProcessor();
      
      private var moneySellProcessor_:MoneySellProcessor = new MoneySellProcessor();
      
      private var tutorProcessor_:TutorProcessor = new TutorProcessor();
      
      private var war3V3PanelProcessor_:War3V3PanelProcessor = new War3V3PanelProcessor();
      
      private var swordProcessor_:SwordProcessor = new SwordProcessor();
      
      private var zhongQiuHuodongProcessor_:ZhongQiuHuodongProcessor = new ZhongQiuHuodongProcessor();
      
      private var war3V3SomeoneLeaveMatchingProcessor_:War3V3SomeoneLeaveMatchingProcessor = new War3V3SomeoneLeaveMatchingProcessor();
      
      private var war3V3CountDownProcessor_:War3V3CountDownProcessor = new War3V3CountDownProcessor();
      
      private var auctionProcessor_:Object = new AuctionProcessor();
      
      public function ChannelClient(param1:String, param2:int)
      {
         super(param1,param2);
      }
      
      public function getEventProcessor() : EventProcessor
      {
         return this.eventProcessor_;
      }
      
      public function get lingEquipKaiGuang() : LingEquipProcessor
      {
         return this.lingEquipKaiGuang_;
      }
      
      public function get renJuProcessor() : RenJuProcessor
      {
         return this.renJuProcessor_;
      }
      
      override protected function getProcessors() : Array
      {
         var _loc1_:Array = super.getProcessors();
         _loc1_.push(this.allInOne_);
         _loc1_.push(this.petProcessor_);
         _loc1_.push(this.partyProcessor_);
         _loc1_.push(this.tradeProcessor_);
         _loc1_.push(this.buddyProcessor_);
         _loc1_.push(this.storageProcessor_);
         _loc1_.push(this.npcShopProcessor_);
         _loc1_.push(this.lingEquipKaiGuang_);
         _loc1_.push(this.renJuProcessor_);
         _loc1_.push(this.questProcessor_);
         _loc1_.push(this.npcTalkProcessor_);
         _loc1_.push(this.chatProcessor_);
         _loc1_.push(this.inventoryProcessor_);
         _loc1_.push(this.cashShopProcessor_);
         _loc1_.push(this.useCashItemProcessor_);
         _loc1_.push(this.reactorProcessor_);
         _loc1_.push(this.messengerProcessor_);
         _loc1_.push(this.cpyProcessor_);
         _loc1_.push(this.itemChangeProcessor_);
         _loc1_.push(this.eventProcessor_);
         _loc1_.push(this.stallProcessor_);
         _loc1_.push(this.healProcessor_);
         _loc1_.push(this.fudaiProcessor_);
         _loc1_.push(this.skillChangeProcessor_);
         _loc1_.push(this.maiProcessor_);
         _loc1_.push(this.lianzhanProcessor_);
         _loc1_.push(this.itemEffectProcessor_);
         _loc1_.push(this.giftProcessor_);
         _loc1_.push(this.chengjiuProcessor_);
         _loc1_.push(this.paihangProcessor_);
         _loc1_.push(this.banghuiProcessor_);
         _loc1_.push(this.cardProcessor_);
         _loc1_.push(this.pveProcessor_);
         _loc1_.push(this.openPvpProcessor_);
         _loc1_.push(this.hangProcessor_);
         _loc1_.push(this.huodongProcessor_);
         _loc1_.push(this.sysbuffProcessor_);
         _loc1_.push(this.friendProcessor_);
         _loc1_.push(this.tutorProcessor_);
         _loc1_.push(this.flagProcessor_);
         _loc1_.push(this.anqiProcessor_);
         _loc1_.push(this.xieLunYanProcessor_);
         _loc1_.push(this.exchangeprocessor_);
         _loc1_.push(this.buffHeChengProcessor_);
         _loc1_.push(this.spiritProcessor_);
         _loc1_.push(this.warBagProcessor_);
         _loc1_.push(this.warPanelProcessor_);
         _loc1_.push(this.warFlagProcessor_);
         _loc1_.push(this.war3V3PanelProcessor_);
         _loc1_.push(this.war3V3FlagOccupationProcessor_);
         _loc1_.push(this.war3V3StaticsDuringWarProcessor_);
         _loc1_.push(this.war3V3StaticsEndWarProcessor_);
         _loc1_.push(this.war3V3StartInfoProcessor_);
         _loc1_.push(this.war3V3CountDownProcessor_);
         _loc1_.push(this.war3V3SomeoneLeaveMatchingProcessor_);
         _loc1_.push(this.swordProcessor_);
         _loc1_.push(this.baoxiangProcessor_);
         _loc1_.push(this.heroProcessor_);
         _loc1_.push(this.hokageCollectionProcessor_);
         _loc1_.push(this.muyeVsXiaoProcessor_);
         _loc1_.push(this.ninja3v3Processor_);
         _loc1_.push(this.pkProcessor_);
         _loc1_.push(this.rouquanProcessor_);
         _loc1_.push(EyeMasteryProcessor.getInstance());
         _loc1_.push(SageProcessor.getInstance());
         _loc1_.push(ByakuganProcessor.getInstance());
         _loc1_.push(this.secondLevelPasswordProcessor_);
         _loc1_.push(this.warWorldcupProcessor_);
         _loc1_.push(this.lunhuiyanProcessor_);
         _loc1_.push(this.banghuiBossProcessor_);
         _loc1_.push(this.moneySellProcessor_);
         _loc1_.push(this.jieyinProcessor_);
         _loc1_.push(this.flyNoticeProcessor_);
         _loc1_.push(this.returnActivityProcessor_);
         _loc1_.push(this.zhongQiuHuodongProcessor_);
         _loc1_.push(this.muyeBattleProcessor_);
         _loc1_.push(this.huoyueduProcessor_);
         _loc1_.push(this.localPkProcessor_);
         _loc1_.push(this.chunjieHuodongProcessor_);
         _loc1_.push(this.globlePaihangProcess_);
         _loc1_.push(this.auctionProcessor_);
         return _loc1_;
      }
      
      public function get chatProcessor() : ChatProcessor
      {
         return this.chatProcessor_;
      }
      
      public function get huoyueduProcessor() : HuoyueduProcessor
      {
         return this.huoyueduProcessor_;
      }
      
      public function get skillChangeProcessor() : SkillChangeProcessor
      {
         return this.skillChangeProcessor_;
      }
      
      public function get petProcessor() : PetProcessor
      {
         return this.petProcessor_;
      }
      
      public function get hangProcessor() : HangProcessor
      {
         return this.hangProcessor_;
      }
      
      public function get banghuiBossProcessor() : BanghuiBossProcessor
      {
         return this.banghuiBossProcessor_;
      }
      
      public function get pveProcessor() : PveActionProcessor
      {
         return this.pveProcessor_;
      }
      
      public function get zhongQiuHuodongProcessor() : ZhongQiuHuodongProcessor
      {
         return this.zhongQiuHuodongProcessor_;
      }
      
      public function get partyProcessor() : PartyProcessor
      {
         return this.partyProcessor_;
      }
      
      public function get chunjieHuodongProcessor() : ChunjieHuodongProcessor
      {
         return this.chunjieHuodongProcessor_;
      }
      
      public function get storageProcessor() : StorageProcessor
      {
         return this.storageProcessor_;
      }
      
      public function get buddyProcessor() : BuddyProcessor
      {
         return this.buddyProcessor_;
      }
      
      public function get itemEffectProcessor() : ItemEffectProcessor
      {
         return this.itemEffectProcessor_;
      }
      
      public function get warBagProcessor() : WarBagProcessor
      {
         return this.warBagProcessor_;
      }
      
      public function get localPkProcessor() : LocalPkProcessor
      {
         return this.localPkProcessor_;
      }
      
      public function get warFlagProcessor() : WarFlagProcessor
      {
         return this.warFlagProcessor_;
      }
      
      public function get moneySellProcessor() : MoneySellProcessor
      {
         return this.moneySellProcessor_;
      }
      
      public function get warWorldcupProcessor() : WarWorldcupProcessor
      {
         return this.warWorldcupProcessor_;
      }
      
      public function get war3V3StartInfoProcessor() : War3V3StartInfoProcessor
      {
         return this.war3V3StartInfoProcessor_;
      }
      
      public function get allInOneProcessor() : AllInOneProcessor
      {
         return this.allInOne_;
      }
      
      public function get inventoryProcessor() : InventoryProcessor
      {
         return this.inventoryProcessor_;
      }
      
      public function get mapFlagProcessor() : MapFlagProcessor
      {
         return this.flagProcessor_;
      }
      
      public function get copyProcessor() : CopyProcessor
      {
         return this.cpyProcessor_;
      }
      
      public function get secondLevelPasswordProcessor() : SecondLevelPasswordProcessor
      {
         return this.secondLevelPasswordProcessor_;
      }
      
      public function get paihangProcessor() : PaiHangProcessor
      {
         return this.paihangProcessor_;
      }
      
      public function get fudaiProcessor() : FudaiProcessor
      {
         return this.fudaiProcessor_;
      }
      
      public function get maiProcessor() : MaiProcessor
      {
         return this.maiProcessor_;
      }
      
      public function get messengerProcessor() : MessengerProcessor
      {
         return this.messengerProcessor_;
      }
      
      override protected function get tickmode() : Boolean
      {
         return false;
      }
      
      public function get war3V3StaticsDuringWarProcessor() : War3V3StaticsDuringWarProcessor
      {
         return this.war3V3StaticsDuringWarProcessor_;
      }
      
      public function get war3V3StaticsEndWarProcessor() : War3V3StaticsEndWarProcessor
      {
         return this.war3V3StaticsEndWarProcessor_;
      }
      
      public function get lianzhanProcessor() : LianzhanProcessor
      {
         return this.lianzhanProcessor_;
      }
      
      public function get pkProcessor() : PkProcessor
      {
         return this.pkProcessor_;
      }
      
      public function get jieyinProcessor() : JieYinProcessor
      {
         return this.jieyinProcessor_;
      }
      
      public function get npcShopProcessor() : NPCShopProcessor
      {
         return this.npcShopProcessor_;
      }
      
      public function get channelListener() : IChannelClientListener
      {
         return baseListener as IChannelClientListener;
      }
      
      public function get returnActivityProcessor() : ReturnActivityProcessor
      {
         return this.returnActivityProcessor_;
      }
      
      public function get chengjiuProcessor() : ChengJiuProcessor
      {
         return this.chengjiuProcessor_;
      }
      
      public function get buffHeChengProcessor() : BuffHeChengProcessor
      {
         return this.buffHeChengProcessor_;
      }
      
      public function get anqiProcessor() : AnQiProcessor
      {
         return this.anqiProcessor_;
      }
      
      public function get reactorProcessor() : ReactorProcessor
      {
         return this.reactorProcessor_;
      }
      
      public function get swordProcessor() : SwordProcessor
      {
         return this.swordProcessor_;
      }
      
      public function get lunhuiyanProcessor() : LunHuiYanProcessor
      {
         return this.lunhuiyanProcessor_;
      }
      
      public function get war3V3FlagOccupationProcessor() : War3V3FlagOccupationProcessor
      {
         return this.war3V3FlagOccupationProcessor_;
      }
      
      public function get war3V3PanelProcessor() : War3V3PanelProcessor
      {
         return this.war3V3PanelProcessor_;
      }
      
      public function get banghuiProcessor() : BanghuiProcessor
      {
         return this.banghuiProcessor_;
      }
      
      public function get xieLunYanProcessor() : XielunyanProcessor
      {
         return this.xieLunYanProcessor_;
      }
      
      public function get globlePaihangProcess() : GloblePaihangProcessor
      {
         return this.globlePaihangProcess_;
      }
      
      public function get baoxiangProcessor() : BaoXiangProcessor
      {
         return this.baoxiangProcessor_;
      }
      
      public function get giftProcessor() : GiftProcessor
      {
         return this.giftProcessor_;
      }
      
      public function get muyeBattleProcessor() : MuyeBattleProcessor
      {
         return this.muyeBattleProcessor_;
      }
      
      public function get war3V3SomeoneLeaveMatchingProcessor() : War3V3SomeoneLeaveMatchingProcessor
      {
         return this.war3V3SomeoneLeaveMatchingProcessor_;
      }
      
      public function get cardProcessor() : CardProcessor
      {
         return this.cardProcessor_;
      }
      
      public function get rouquanProcessor() : RouQuanProcessor
      {
         return this.rouquanProcessor_;
      }
      
      public function get muyeVsXiaoProcessor() : MuyeVsXiaoProcessor
      {
         return this.muyeVsXiaoProcessor_;
      }
      
      public function get ninja3v3Processor() : Ninja3v3Processor
      {
         return this.ninja3v3Processor_;
      }
      
      public function get war3V3CountDownProcessor() : War3V3CountDownProcessor
      {
         return this.war3V3CountDownProcessor_;
      }
      
      public function get tradeProcessor() : TradeProcessor
      {
         return this.tradeProcessor_;
      }
      
      public function get healProcessor() : HealProcessor
      {
         return this.healProcessor_;
      }
      
      public function get friendProcessor() : FriendProcessor
      {
         return this.friendProcessor_;
      }
      
      public function get useCashItemProcessor() : UseCashItemProcessor
      {
         return this.useCashItemProcessor_;
      }
      
      public function get huodongProcessor() : HuodongActionProcessor
      {
         return this.huodongProcessor_;
      }
      
      public function get flyNoticeProcessor() : FlyNoticeProcessor
      {
         return this.flyNoticeProcessor_;
      }
      
      public function get exchangeProcessor() : ExchangeProcessor
      {
         return this.exchangeprocessor_;
      }
      
      public function set channelListener(param1:IChannelClientListener) : void
      {
         baseListener = param1;
      }
      
      public function get systembuffProcessor() : SystemBuffProcessor
      {
         return this.sysbuffProcessor_;
      }
      
      public function get heroProcessor() : HeroProcessor
      {
         return this.heroProcessor_;
      }
      
      public function get hokageCollectionProcessor() : HokageCollectionProcessor
      {
         return this.hokageCollectionProcessor_;
      }
      
      public function get spiritProcessor() : SpiritProcessor
      {
         return this.spiritProcessor_;
      }
      
      public function getStallProcessor() : StallProcessor
      {
         return this.stallProcessor_;
      }
      
      public function get questProcessor() : QuestProcessor
      {
         return this.questProcessor_;
      }
      
      public function get cashShopProcessor() : CashShopProcessor
      {
         return this.cashShopProcessor_;
      }
      
      public function get npcTalkProcessor() : NPCTalkProcessor
      {
         return this.npcTalkProcessor_;
      }
      
      public function get openPvpProcessor() : OpenPvpProcessor
      {
         return this.openPvpProcessor_;
      }
      
      public function get warPanelProcessor() : WarPanelProcessor
      {
         return this.warPanelProcessor_;
      }
      
      public function getItemChangeProcessor() : ItemChangeProcessor
      {
         return this.itemChangeProcessor_;
      }
      
      public function get tutorProcessor() : TutorProcessor
      {
         return this.tutorProcessor_;
      }
      
      public function requestAuctionOpenPanel() : void
      {
         var _loc1_:ByteArray = PacketCreator.getEmptyPacket();
         _loc1_.writeInt(0);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc1_);
      }
      
      public function requestAuctionListItem(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:ByteArray = PacketCreator.getEmptyPacket();
         _loc6_.writeInt(1);
         _loc6_.writeShort(param1);
         _loc6_.writeInt(param2);
         _loc6_.writeInt(param3);
         _loc6_.writeInt(param4);
         _loc6_.writeInt(param5);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc6_);
      }
      
      public function requestAuctionBid(param1:int, param2:int, param3:Boolean = false) : void
      {
         var _loc4_:ByteArray = PacketCreator.getEmptyPacket();
         _loc4_.writeInt(2);
         _loc4_.writeInt(param1);
         _loc4_.writeInt(param2);
         _loc4_.writeBoolean(param3);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc4_);
      }
      
      public function requestAuctionClaim(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(3);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc2_);
      }
      
      public function requestAuctionCancel(param1:int) : void
      {
         var _loc2_:ByteArray = PacketCreator.getEmptyPacket();
         _loc2_.writeInt(4);
         _loc2_.writeInt(param1);
         sendPacket(SendOpCodes.AUCTION_ACTION,_loc2_);
      }
      
      public function requestEdoTenseiControl(param1:int, param2:Boolean) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeBoolean(param2);
         sendPacket(SendOpCodes.EDO_TENSEI_CONTROL,_loc3_);
      }
      
      public function requestNews() : void
      {
         sendPacket(SendOpCodes.NEWS,PacketCreator.getEmptyPacket());
      }
      
      public function requestEffectSwitch(param1:int, param2:int) : void
      {
         var _loc3_:ByteArray = PacketCreator.getEmptyPacket();
         _loc3_.writeInt(param1);
         _loc3_.writeInt(param2);
         sendPacket(SendOpCodes.EFFECT_SWITCH,_loc3_);
      }
      
      public function requestAutoSellConfig(param1:int, param2:int, param3:int, param4:int) : void
      {
         var _loc5_:ByteArray = PacketCreator.getEmptyPacket();
         _loc5_.writeInt(param1);
         _loc5_.writeInt(param2);
         _loc5_.writeInt(param3);
         _loc5_.writeInt(param4);
         sendPacket(SendOpCodes.AUTO_SELL_CONFIG,_loc5_);
      }
      
      public function get auctionProcessor() : Object
      {
         return this.auctionProcessor_;
      }
   }
}

